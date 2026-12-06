"""FastAPI-фасад трендвотчера.

Состояние — через БД, живой поток — через SSE из шины конвейера.
Браузер никогда не подключается к Kafka напрямую.
"""

from __future__ import annotations

import asyncio
import json
import logging
from contextlib import asynccontextmanager
from datetime import datetime
from typing import Any

from pathlib import Path

from fastapi import Depends, FastAPI, Query, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse, StreamingResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field

from backend.digest.builder import (
    DigestSignalView,
    build_digest,
)
from backend.models.signals import Category
from backend.pipeline.bus import Event, MemoryBus, Topic, build_bus
from backend.pipeline.settings import PipelineSettings

logger = logging.getLogger(__name__)

settings = PipelineSettings()
bus = build_bus(settings.mode.value, settings.bootstrap, group_prefix=settings.group_prefix)


@asynccontextmanager
async def lifespan(_: FastAPI):
    logger.info("API стартует в режиме шины %s", settings.mode.value)
    yield
    await bus.close()


app = FastAPI(title="Trendwatcher API", version="0.2.0", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://127.0.0.1:8005", "http://localhost:8005", "null"],
    allow_methods=["*"],
    allow_headers=["*"],
)

STATIC_DIR = Path(__file__).resolve().parent / "static"
app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")

from backend.api.analytics import router as analytics_router  # noqa: E402

app.include_router(analytics_router)


@app.get("/", include_in_schema=False)
async def index():
    return FileResponse(STATIC_DIR / "index.html")


class SignalOut(BaseModel):
    id: str
    headline: str
    category: Category
    hotness: float
    why_now: str
    summary: str
    draft: str
    confidence_score: float
    hotness_breakdown: dict[str, Any] = Field(default_factory=dict)
    sources: list[dict[str, Any]] = Field(default_factory=list)


class DigestOut(BaseModel):
    title: str
    target_role: str
    period_from: datetime
    period_to: datetime
    item_count: int
    markdown: str


class IngestRequest(BaseModel):
    title: str
    content: str
    url: str
    source_name: str = "manual"


async def get_session():
    """Возвращает сессию БД; тесты подменяют зависимость."""
    from backend.core.database import database

    async with database.get_session() as session:
        yield session


# --- здоровье -----------------------------------------------------------------


@app.get("/api/health")
async def health() -> dict[str, Any]:
    return {
        "status": "ok",
        "bus_mode": settings.mode.value,
        "llm_temperature": settings.llm.temperature,
    }


# --- сигналы -------------------------------------------------------------------


async def _fetch_signals(
    session,
    *,
    category: Category | None,
    min_hotness: float,
    limit: int,
) -> list[SignalOut]:
    from sqlalchemy import select

    from backend.models.cluster_items import ClusterItem
    from backend.models.raw_publications import RawPublication
    from backend.models.signal_sources import SignalSource
    from backend.models.signals import Signal
    from backend.models.sources import Source
    from backend.scoring import ClusterFacts, score_signal

    stmt = select(Signal).order_by(Signal.hotness.desc()).limit(limit)
    if category is not None:
        stmt = stmt.where(Signal.category == category)
    stmt = stmt.where(Signal.hotness >= min_hotness)
    signals = (await session.execute(stmt)).scalars().all()

    source_names = {
        row.id: row.name
        for row in (await session.execute(select(Source))).scalars().all()
    }

    result: list[SignalOut] = []
    for signal in signals:
        sources = (
            await session.execute(
                select(RawPublication, ClusterItem.is_primary)
                .join(SignalSource, SignalSource.publication_id == RawPublication.id)
                .join(ClusterItem, ClusterItem.publication_id == RawPublication.id)
                .where(SignalSource.signal_id == signal.id)
            )
        ).all()

        members = [publication for publication, _ in sources]
        independent = {publication.source_id for publication in members}
        reliabilities = [
            next(
                (
                    row.reliability_score
                    for row in (await session.execute(select(Source))).scalars().all()
                    if row.id == source_id
                ),
                7.0,
            )
            for source_id in independent
        ]
        primary = next(
            (publication for publication, is_primary in sources if is_primary), None
        )
        breakdown = {}
        if primary is not None:
            facts = ClusterFacts(
                published_at=primary.published_at,
                member_count=len(members),
                independent_source_count=len(independent),
                mean_reliability=(
                    sum(reliabilities) / len(reliabilities) if reliabilities else 7.0
                ),
                duplicate_count=max(0, len(members) - len(independent)),
            )
            breakdown = score_signal(
                category=signal.category,
                llm_relevance=0.5,
                facts=facts,
            ).as_dict()

        result.append(
            SignalOut(
                id=str(signal.id),
                headline=signal.headline,
                category=signal.category,
                hotness=signal.hotness,
                why_now=signal.why_now,
                summary=signal.summary,
                draft=signal.draft,
                confidence_score=signal.confidence_score,
                hotness_breakdown=breakdown,
                sources=[
                    {
                        "url": publication.url,
                        "source_name": source_names.get(publication.source_id),
                        "title": publication.title,
                        "published_at": publication.published_at,
                        "is_primary": is_primary,
                    }
                    for publication, is_primary in sources[:3]
                ],
            )
        )
    return result


@app.get("/api/signals", response_model=list[SignalOut])
async def list_signals(
    category: Category | None = None,
    min_hotness: float = Query(0.0, ge=0.0, le=100.0),
    limit: int = Query(20, ge=1, le=100),
    session=Depends(get_session),
) -> list[SignalOut]:
    return await _fetch_signals(
        session, category=category, min_hotness=min_hotness, limit=limit
    )


@app.post("/api/publications")
async def ingest_publication(item: IngestRequest) -> dict[str, str]:
    """Ручная загрузка публикации в конвейер: удобно для демо без RSS."""
    from backend.pipeline.workers import url_key

    event = Event(
        topic=Topic.PUBLICATIONS_RAW,
        key=url_key(item.url or item.title),
        payload={
            "title": item.title,
            "content": item.content,
            "url": item.url,
            "source_name": item.source_name,
            "published_at": datetime.utcnow().isoformat(),
        },
        trace_id="api-manual",
    )
    await bus.publish(event)
    return {"event_id": event.event_id, "key": event.key}


# --- дайджест ------------------------------------------------------------------


def _to_view(payload: dict[str, Any]) -> DigestSignalView:
    return DigestSignalView(
        signal_id=str(payload.get("signal_id", "")),
        headline=payload.get("headline", ""),
        category=Category(payload.get("category", "NONE")),
        hotness=float(payload.get("hotness", 0.0)),
        why_now=payload.get("why_now", ""),
        summary=payload.get("summary", ""),
        draft=payload.get("draft", ""),
        confidence=float(payload.get("confidence_score", 0.0)),
        primary_url=(payload.get("sources") or [{}])[0].get("url"),
        primary_source=(payload.get("sources") or [{}])[0].get("source_name"),
        other_sources=max(0, len(payload.get("sources") or []) - 1),
        published_at=None,
    )


@app.post("/api/digests", response_model=DigestOut)
async def build_digest_endpoint(
    role: str = "retail_product_manager",
    session=Depends(get_session),
) -> DigestOut:
    signals = await _fetch_signals(
        session, category=None, min_hotness=0.0, limit=200
    )
    views = [_to_view(s.model_dump()) for s in signals]
    digest = build_digest(
        views,
        role=role,
        min_hotness=settings.scoring.min_hotness_for_digest,
        limit=settings.scoring.digest_limit,
        period_hours=settings.scoring.digest_period_hours,
    )
    await bus.publish(
        Event(
            topic=Topic.DIGEST_READY,
            key=digest.target_role,
            payload={
                "target_role": digest.target_role,
                "item_count": len(digest.items),
                "markdown": digest.markdown,
            },
        )
    )
    return DigestOut(
        title=digest.title,
        target_role=digest.target_role,
        period_from=digest.period_from,
        period_to=digest.period_to,
        item_count=len(digest.items),
        markdown=digest.markdown,
    )


# --- живой поток -----------------------------------------------------------------


SSE_TOPICS = (
    Topic.PUBLICATIONS_RAW,
    Topic.PUBLICATIONS_EMBEDDED,
    Topic.PUBLICATIONS_CLUSTERED,
    Topic.SIGNALS_CREATED,
    Topic.DIGEST_READY,
)


@app.get("/api/events")
async def events(request: Request, limit: int = 200) -> StreamingResponse:
    """SSE: клиент видит каждый шаг конвейера, без опроса БД."""
    if not isinstance(bus, MemoryBus):
        return StreamingResponse(
            _kafka_stream(request),
            media_type="text/event-stream",
            headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
        )
    return StreamingResponse(
        _memory_stream(request, bus, limit),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )


async def _memory_stream(request: Request, memory_bus: MemoryBus, limit: int):
    for topic in SSE_TOPICS:
        for event in memory_bus.history(topic, limit=20):
            yield _sse(event)
    queues = [await memory_bus.subscribe(topic) for topic in SSE_TOPICS]
    try:
        while True:
            if await request.is_disconnected():
                break
            pending = asyncio.gather(
                *[queue.get() for queue in queues], return_exceptions=True
            )
            done, _ = await asyncio.wait(
                {asyncio.ensure_future(pending)}, timeout=20.0
            )
            if not done:
                yield ": keep-alive\n\n"
                continue
            for result in done.pop().result():
                if isinstance(result, Event):
                    yield _sse(result)
    finally:
        for topic, queue in zip(SSE_TOPICS, queues, strict=True):
            await memory_bus.unsubscribe(topic, queue)


async def _kafka_stream(request: Request):
    iterator = bus.stream(Topic.SIGNALS_CREATED, f"{settings.group_prefix}-ui")
    async for event in iterator:
        if await request.is_disconnected():
            break
        yield _sse(event)


def _sse(event: Event) -> str:
    body = json.dumps(event.envelope(), ensure_ascii=False)
    return f"event: {event.event_type}\ndata: {body}\n\n"
