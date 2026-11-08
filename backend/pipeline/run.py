"""Оркестратор конвейера.

inline: батч публикаций проходит шаги в процессе через MemoryBus.
kafka:  шаги становятся воркерами, каждый читает свой топик.

Запуск:
    python -m backend.pipeline.run --mode inline --batch data/raw/demo_batch.json
    python -m backend.pipeline.run --mode kafka
"""

from __future__ import annotations

import argparse
import asyncio
import json
import logging
import sys
from pathlib import Path
from typing import Any

from backend.pipeline.bus import Event, MemoryBus, Topic, build_bus
from backend.pipeline.settings import PipelineSettings
from backend.pipeline.workers import Worker, build_filter_handler, url_key

logger = logging.getLogger(__name__)

DEMO_BATCH = Path(__file__).resolve().parent.parent.parent / "data" / "raw" / "demo_batch.json"


def make_events(items: list[dict[str, Any]], trace_id: str) -> list[Event]:
    events: list[Event] = []
    for item in items:
        url = item.get("url", "")
        events.append(
            Event(
                topic=Topic.PUBLICATIONS_RAW,
                key=url_key(url or item.get("title", "")),
                trace_id=trace_id,
                payload={
                    "title": item.get("title", ""),
                    "content": item.get("content", ""),
                    "url": url,
                    "source_name": item.get("source_name", "demo"),
                    "published_at": item.get("published_at"),
                },
            )
        )
    return events


async def run_inline(settings: PipelineSettings, batch: Path) -> dict[str, Any]:
    """Прогон демо-батча: виден путь публикация → решение → сигнал."""
    data = json.loads(batch.read_text(encoding="utf-8"))
    items = data["publications"] if isinstance(data, dict) else data

    bus = MemoryBus(history=500)
    output: list[dict[str, Any]] = []
    await bus.subscribe(Topic.PUBLICATIONS_RAW)

    filter_handler = build_filter_handler(
        settings.ingest.keywords,
        settings.ingest.min_content_chars,
    )

    published = 0
    for event in make_events(items, trace_id="inline-demo"):
        await bus.publish(event)
        published += 1
        for out in await filter_handler(event):
            await bus.publish(out)

    queue = await bus.subscribe(Topic.PUBLICATIONS_RAW)
    while not queue.empty():
        processed = queue.get_nowait()
        payload = processed.payload
        output.append(
            {
                "key": processed.key,
                "title": payload.get("title"),
                "dropped": payload.get("dropped", False),
                "noise_reason": payload.get("noise_reason"),
            }
        )

    await bus.close()
    dropped = sum(1 for item in output if item["dropped"])
    summary = {
        "mode": "inline",
        "published": published,
        "relevant": published - dropped,
        "dropped": dropped,
        "items": output,
    }
    logger.info(
        "Прогон завершён: %s публикаций, %s прошли фильтр, %s шума",
        published, published - dropped, dropped,
    )
    return summary


async def run_kafka(settings: PipelineSettings) -> None:
    """Долгоживущие воркеры. Обработчики остальных стадий подключаются здесь."""
    bus = build_bus("kafka", settings.bootstrap, group_prefix=settings.group_prefix)
    workers = [
        Worker(
            bus=bus,
            topic=Topic.PUBLICATIONS_RAW,
            group=f"{settings.group_prefix}-filter",
            handler=build_filter_handler(
                settings.ingest.keywords,
                settings.ingest.min_content_chars,
            ),
            max_retries=settings.max_retries,
        ),
    ]
    for worker in workers:
        worker.start()
        logger.info("Воркер %s запущен (группа %s)", worker.topic, worker.group)

    try:
        await asyncio.Event().wait()
    finally:
        for worker in workers:
            await worker.stop()
        await bus.close()


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Оркестратор Trendwatcher")
    parser.add_argument("--mode", choices=["inline", "kafka"], default="inline")
    parser.add_argument("--batch", type=Path, default=DEMO_BATCH)
    args = parser.parse_args(argv)

    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
    )
    settings = PipelineSettings(mode=args.mode)

    if args.mode == "inline":
        result = asyncio.run(run_inline(settings, args.batch))
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        asyncio.run(run_kafka(settings))
    return 0


if __name__ == "__main__":
    sys.exit(main())
