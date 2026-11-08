"""Консьюмеры конвейера: от сырой публикации до дайджеста.

Каждый шаг читает один топик и публикует результат в следующий.
Логика обработки переиспользует существующие сервисы репозитория.
"""

from __future__ import annotations

import asyncio
import hashlib
import logging
from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from typing import Any

from backend.pipeline.bus import Bus, Event, Topic

logger = logging.getLogger(__name__)

Handler = Callable[[Event], Awaitable[list[Event]]]


def url_key(url: str) -> str:
    """Ключ идемпотентности: один и тот же материал всегда в одной партиции."""
    return hashlib.sha1(url.strip().lower().encode("utf-8")).hexdigest()[:16]


def is_relevant(title: str, content: str, keywords: tuple[str, ...]) -> bool:
    text = f"{title} {content}".lower()
    return any(word in text for word in keywords)


def noise_reason(
    title: str,
    content: str,
    keywords: tuple[str, ...],
    min_chars: int,
) -> str | None:
    if len(content.strip()) < min_chars:
        return f"слишком короткий текст ({len(content.strip())} символов)"
    if not is_relevant(title, content, keywords):
        return "нет финтех-терминов: тема вне банковских продуктов и сервисов"
    return None


@dataclass(slots=True)
class Worker:
    """Долгоживущий консьюмер с ретраями и отправкой в DLQ."""

    bus: Bus
    topic: str
    group: str
    handler: Handler
    max_retries: int = 3
    _task: asyncio.Task | None = field(default=None, init=False)

    async def _run(self) -> None:
        async for event in self.bus.stream(self.topic, self.group):
            for attempt in range(1, self.max_retries + 1):
                try:
                    outputs = await self.handler(event)
                    for out in outputs:
                        await self.bus.publish(out)
                    break
                except Exception as exc:  # noqa: BLE001 — решение о DLQ ниже
                    logger.warning(
                        "Шаг %s, попытка %s/%s, событие %s: %s",
                        self.topic, attempt, self.max_retries, event.key, exc,
                    )
                    if attempt == self.max_retries:
                        await self.bus.publish(
                            Event(
                                topic=Topic.DLQ,
                                key=event.key,
                                payload={
                                    "failed_topic": self.topic,
                                    "error": str(exc),
                                    "original": event.payload,
                                },
                            )
                        )
                    else:
                        await asyncio.sleep(0.5 * 2 ** (attempt - 1))

    def start(self) -> None:
        self._task = asyncio.create_task(self._run(), name=f"worker:{self.topic}")

    async def stop(self) -> None:
        if self._task is not None:
            self._task.cancel()
            try:
                await self._task
            except asyncio.CancelledError:
                pass
            self._task = None


def build_filter_handler(keywords: tuple[str, ...], min_chars: int) -> Handler:
    """Ingest → фильтр шума: шум публикуется отдельным маркером для UI."""

    async def handler(event: Event) -> list[Event]:
        payload: dict[str, Any] = event.payload
        reason = noise_reason(
            payload.get("title", ""),
            payload.get("content", ""),
            keywords,
            min_chars,
        )
        if reason is not None:
            return [
                Event(
                    topic=Topic.PUBLICATIONS_RAW,
                    key=event.key,
                    payload={**payload, "dropped": True, "noise_reason": reason},
                )
            ]
        return [
            Event(
                topic=Topic.PUBLICATIONS_RAW,
                key=event.key,
                payload={**payload, "dropped": False},
            )
        ]

    return handler
