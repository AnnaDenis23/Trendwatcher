"""Дополнительные эндпоинты: статистика, источники, лента публикаций."""

from __future__ import annotations

from collections import Counter
from datetime import UTC, datetime, timedelta
from typing import Any

from fastapi import APIRouter, Depends, Query
from sqlalchemy import func, select

router = APIRouter()


async def get_session():
    from backend.core.database import database

    async with database.get_session() as session:
        yield session


@router.get("/api/stats")
async def stats(session=Depends(get_session)) -> dict[str, Any]:
    """Воронка конвейера: собрано → отсеяно → сигналов → в дайджесте."""
    from backend.models.cluster_items import ClusterItem
    from backend.models.raw_publications import RawPublication
    from backend.models.signals import Category, Signal
    from backend.models.sources import Source

    total = (await session.execute(select(func.count(RawPublication.id)))).scalar() or 0
    clusters = (await session.execute(select(func.count(ClusterItem.id)))).scalar() or 0

    by_category = (
        await session.execute(
            select(Signal.category, func.count(Signal.id), func.avg(Signal.hotness))
            .group_by(Signal.category)
        )
    ).all()

    noisy = sum(count for cat, count, _ in by_category if cat is Category.NONE)
    useful = sum(count for cat, count, _ in by_category if cat is not Category.NONE)

    sources = (await session.execute(select(Source))).scalars().all()
    per_source = (
        await session.execute(
            select(RawPublication.source_id, func.count(RawPublication.id))
            .group_by(RawPublication.source_id)
        )
    ).all()
    counts = {source_id: count for source_id, count in per_source}

    last_pub = (
        await session.execute(select(func.max(RawPublication.published_at)))
    ).scalar()

    return {
        "publications": total,
        "clusters": clusters,
        "signals": useful,
        "noise": noisy,
        "noise_share": round(noisy / (useful + noisy), 3) if (useful + noisy) else 0.0,
        "last_publication": last_pub,
        "categories": [
            {
                "category": cat.value,
                "count": count,
                "avg_hotness": round(float(avg or 0), 1),
            }
            for cat, count, avg in sorted(by_category, key=lambda r: -r[1])
        ],
        "sources": [
            {
                "id": source.id,
                "name": source.name,
                "reliability": source.reliability_score,
                "publications": counts.get(source.id, 0),
            }
            for source in sources
        ],
    }


@router.get("/api/publications")
async def publications(
    limit: int = Query(30, ge=1, le=200),
    session=Depends(get_session),
) -> list[dict[str, Any]]:
    """Сырые публикации с признаком попадания в сигнал."""
    from backend.models.cluster_items import ClusterItem
    from backend.models.raw_publications import RawPublication
    from backend.models.signals import Signal
    from backend.models.sources import Source

    rows = (
        await session.execute(
            select(RawPublication, Source.name, ClusterItem.cluster_id, Signal.id)
            .join(Source, Source.id == RawPublication.source_id, isouter=True)
            .join(ClusterItem, ClusterItem.publication_id == RawPublication.id, isouter=True)
            .join(Signal, Signal.cluster_id == ClusterItem.cluster_id, isouter=True)
            .order_by(RawPublication.published_at.desc())
            .limit(limit)
        )
    ).all()

    return [
        {
            "id": str(pub.id),
            "title": pub.title,
            "url": pub.url,
            "source": name,
            "published_at": pub.published_at,
            "cluster_id": str(cluster_id) if cluster_id else None,
            "signal_id": str(signal_id) if signal_id else None,
        }
        for pub, name, cluster_id, signal_id in rows
    ]


@router.get("/api/activity")
async def activity(days: int = Query(14, ge=1, le=90), session=Depends(get_session)):
    """Сколько сигналов появлялось по дням."""
    from backend.models.cluster_items import ClusterItem
    from backend.models.raw_publications import RawPublication
    from backend.models.signals import Signal

    cutoff = datetime.now(UTC) - timedelta(days=days)
    rows = (
        await session.execute(
            select(func.date(RawPublication.published_at), func.count(Signal.id))
            .join(ClusterItem, ClusterItem.publication_id == RawPublication.id)
            .join(Signal, Signal.cluster_id == ClusterItem.cluster_id)
            .where(RawPublication.published_at >= cutoff)
            .group_by(func.date(RawPublication.published_at))
            .order_by(func.date(RawPublication.published_at))
        )
    ).all()
    return [{"date": str(day), "signals": count} for day, count in rows]
