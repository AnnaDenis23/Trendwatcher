"""Транспорт конвейера: Erlang-style событийная шина.

Две реализации с одинаковым интерфейсом: MemoryBus (inline, без брокера)
и KafkaBus (aiokafka). Потребители и API не знают, кто стоит за интерфейсом.
"""

from __future__ import annotations

import asyncio
import json
import logging
import uuid
from collections.abc import AsyncIterator
from dataclasses import dataclass, field
from datetime import UTC, datetime
from typing import Any, Protocol

logger = logging.getLogger(__name__)


class Topic:
    PUBLICATIONS_RAW = "publications.raw"
    PUBLICATIONS_EMBEDDED = "publications.embedded"
    PUBLICATIONS_CLUSTERED = "publications.clustered"
    SIGNALS_CREATED = "signals.created"
    DIGEST_READY = "digest.ready"
    DLQ = "pipeline.dlq"


ALL_TOPICS: tuple[str, ...] = (
    Topic.PUBLICATIONS_RAW,
    Topic.PUBLICATIONS_EMBEDDED,
    Topic.PUBLICATIONS_CLUSTERED,
    Topic.SIGNALS_CREATED,
    Topic.DIGEST_READY,
    Topic.DLQ,
)


@dataclass(slots=True)
class Event:
    topic: str
    key: str
    payload: dict[str, Any]
    event_type: str = ""
    schema_version: int = 1
    event_id: str = field(default_factory=lambda: f"evt_{uuid.uuid4().hex[:20]}")
    occurred_at: str = field(
        default_factory=lambda: datetime.now(UTC).isoformat()
    )
    trace_id: str | None = None

    def envelope(self) -> dict[str, Any]:
        return {
            "event_id": self.event_id,
            "event_type": self.event_type or self.topic.replace(".", "_"),
            "occurred_at": self.occurred_at,
            "schema_version": self.schema_version,
            "trace_id": self.trace_id,
            "payload": self.payload,
        }

    def to_bytes(self) -> bytes:
        return json.dumps(self.envelope(), ensure_ascii=False).encode("utf-8")

    @classmethod
    def from_bytes(cls, topic: str, key: str, raw: bytes) -> "Event":
        body = json.loads(raw.decode("utf-8"))
        return cls(
            topic=topic,
            key=key,
            payload=body.get("payload", {}),
            event_type=body.get("event_type", ""),
            schema_version=int(body.get("schema_version", 1)),
            event_id=body.get("event_id", f"evt_{uuid.uuid4().hex[:20]}"),
            occurred_at=body.get("occurred_at", datetime.now(UTC).isoformat()),
            trace_id=body.get("trace_id"),
        )


class Bus(Protocol):
    async def publish(self, event: Event) -> None: ...

    def stream(self, topic: str, group: str | None = None) -> AsyncIterator[Event]: ...

    async def close(self) -> None: ...


class MemoryBus:
    """Шина в процессе: fan-out по подписчикам, история для отладки."""

    def __init__(self, history: int = 200) -> None:
        self._queues: dict[str, list[asyncio.Queue[Event]]] = {}
        self._history: dict[str, list[Event]] = {topic: [] for topic in ALL_TOPICS}
        self._history_limit = history
        self._lock = asyncio.Lock()

    async def publish(self, event: Event) -> None:
        async with self._lock:
            store = self._history.setdefault(event.topic, [])
            store.append(event)
            del store[: max(0, len(store) - self._history_limit)]
            subscribers = list(self._queues.get(event.topic, []))
        for queue in subscribers:
            await queue.put(event)

    def history(self, topic: str, limit: int = 50) -> list[Event]:
        return self._history.get(topic, [])[-limit:]

    async def subscribe(self, topic: str) -> asyncio.Queue[Event]:
        queue: asyncio.Queue[Event] = asyncio.Queue(maxsize=1000)
        async with self._lock:
            self._queues.setdefault(topic, []).append(queue)
        return queue

    async def unsubscribe(self, topic: str, queue: asyncio.Queue[Event]) -> None:
        async with self._lock:
            queues = self._queues.get(topic, [])
            if queue in queues:
                queues.remove(queue)

    async def stream(self, topic: str, group: str | None = None) -> AsyncIterator[Event]:
        queue = await self.subscribe(topic)
        try:
            while True:
                yield await queue.get()
        finally:
            await self.unsubscribe(topic, queue)

    async def close(self) -> None:
        return None


class KafkaBus:
    """Боевая шина. Ключ сообщения задаёт порядок внутри партиции."""

    def __init__(
        self,
        bootstrap: str,
        *,
        client_id: str = "trendwatcher",
        group_prefix: str = "tw",
    ) -> None:
        self.bootstrap = bootstrap
        self.client_id = client_id
        self.group_prefix = group_prefix
        self._producer = None

    async def _get_producer(self):
        if self._producer is None:
            from aiokafka import AIOKafkaProducer

            self._producer = AIOKafkaProducer(
                bootstrap_servers=self.bootstrap,
                client_id=self.client_id,
                acks="all",
                enable_idempotence=True,
                linger_ms=20,
            )
            await self._producer.start()
        return self._producer

    async def publish(self, event: Event) -> None:
        producer = await self._get_producer()
        await producer.send_and_wait(
            event.topic,
            key=event.key.encode("utf-8"),
            value=event.to_bytes(),
        )

    async def stream(self, topic: str, group: str | None = None) -> AsyncIterator[Event]:
        from aiokafka import AIOKafkaConsumer

        group_id = group or f"{self.group_prefix}-{topic.replace('.', '-')}"
        consumer = AIOKafkaConsumer(
            topic,
            bootstrap_servers=self.bootstrap,
            group_id=group_id,
            client_id=self.client_id,
            enable_auto_commit=False,
            auto_offset_reset="earliest",
        )
        await consumer.start()
        try:
            async for message in consumer:
                event = Event.from_bytes(
                    message.topic,
                    (message.key or b"").decode("utf-8"),
                    message.value,
                )
                yield event
                await consumer.commit()
        finally:
            await consumer.stop()

    async def close(self) -> None:
        if self._producer is not None:
            await self._producer.stop()
            self._producer = None


def build_bus(mode: str, bootstrap: str | None = None, **kwargs: Any) -> Bus:
    if mode == "kafka":
        if not bootstrap:
            raise ValueError("Для режима kafka нужен bootstrap-сервер")
        return KafkaBus(bootstrap, **kwargs)
    if mode == "inline":
        return MemoryBus()
    raise ValueError(f"Неизвестный режим шины: {mode}")
