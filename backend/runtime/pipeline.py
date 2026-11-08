"""Полный конвейер: сбор → векторы → кластеры → карточки → дайджест.

Запуск:
  PYTHONPATH=. APP_CONFIG__DB__URL=... venv/bin/python -m backend.runtime.pipeline --limit 60
"""

from __future__ import annotations

import argparse
import asyncio
import json
import logging

from sqlalchemy import select

from backend.core.config import settings
from backend.core.database import database
from backend.digest.builder import DigestSignalView, build_digest
from backend.ingest.clusterer import cluster_new
from backend.ingest.embedder import embed_pending
from backend.ingest.scraper import scrape
from backend.models.cluster_items import ClusterItem
from backend.models.digest_signals import DigestSignal
from backend.models.digests import Digest
from backend.models.publication_clusters import PublicationCluster
from backend.models.raw_publications import RawPublication
from backend.models.signal_sources import SignalSource
from backend.models.signals import Category, Signal
from backend.models.sources import Source
from backend.models.target_roles import TargetRole
from backend.scoring import ClusterFacts, score_signal
from backend.signals.generator import generate_card

logger = logging.getLogger(__name__)

ROLE_NAME = "retail_product_manager"


async def build_signals(use_llm: bool, limit: int) -> list[dict]:
    """Карточки для кластеров, у которых ещё нет сигнала."""
    created: list[dict] = []
    async with database.get_session() as session:
        sources = {s.id: s for s in (await session.execute(select(Source))).scalars().all()}
        have_signal = set((await session.execute(select(Signal.cluster_id))).scalars().all())

        clusters = (await session.execute(select(PublicationCluster))).scalars().all()
        pending = [c for c in clusters if c.id not in have_signal][:limit]
        logger.info("Кластеров без сигнала: %d", len(pending))

        for cluster in pending:
            items = (
                await session.execute(
                    select(ClusterItem, RawPublication)
                    .join(RawPublication, RawPublication.id == ClusterItem.publication_id)
                    .where(ClusterItem.cluster_id == cluster.id)
                    .order_by(ClusterItem.is_primary.desc())
                )
            ).all()
            if not items:
                continue

            primary = items[0][1]
            publications = [row[1] for row in items]
            independent = {p.source_id for p in publications}
            reliabilities = [
                sources[sid].reliability_score for sid in independent if sid in sources
            ]

            card = await generate_card(
                primary.title,
                primary.content,
                credentials=settings.db.gigachat_credentials,
                use_llm=use_llm,
            )

            facts = ClusterFacts(
                published_at=primary.published_at,
                member_count=len(publications),
                independent_source_count=len(independent),
                mean_reliability=(
                    sum(reliabilities) / len(reliabilities) if reliabilities else 7.0
                ),
                duplicate_count=max(0, len(publications) - len(independent)),
            )
            scored = score_signal(
                category=card.category,
                llm_relevance=card.relevance,
                facts=facts,
            )

            signal = Signal(
                cluster_id=cluster.id,
                category=card.category,
                headline=card.headline,
                hotness=round(scored.hotness, 2),
                why_now=card.why_now[:4000],
                summary=card.summary[:4000],
                draft=card.draft[:4000],
                confidence_score=round(scored.confidence, 3),
            )
            session.add(signal)
            await session.flush()

            for publication in publications:
                session.add(
                    SignalSource(signal_id=signal.id, publication_id=publication.id)
                )

            created.append(
                {
                    "signal_id": signal.id,
                    "headline": signal.headline,
                    "category": card.category,
                    "hotness": signal.hotness,
                    "confidence": signal.confidence_score,
                    "sources": len(publications),
                    "independent": len(independent),
                    "card_source": card.source,
                    "why_now": card.why_now,
                    "summary": card.summary,
                    "draft": card.draft,
                    "primary_url": primary.url,
                    "primary_source": sources.get(primary.source_id).name
                    if primary.source_id in sources
                    else None,
                    "published_at": primary.published_at,
                }
            )

        await session.commit()
    return created


async def save_digest(period_hours: int) -> dict:
    async with database.get_session() as session:
        role = (
            await session.execute(select(TargetRole).where(TargetRole.name == ROLE_NAME))
        ).scalar_one_or_none()
        if role is None:
            role = TargetRole(name=ROLE_NAME)
            session.add(role)
            await session.flush()

        rows = (
            await session.execute(
                select(Signal, RawPublication)
                .join(SignalSource, SignalSource.signal_id == Signal.id)
                .join(RawPublication, RawPublication.id == SignalSource.publication_id)
                .join(ClusterItem, ClusterItem.publication_id == RawPublication.id)
                .where(ClusterItem.is_primary.is_(True))
            )
        ).all()

        views = [
            DigestSignalView(
                signal_id=str(signal.id),
                headline=signal.headline,
                category=signal.category,
                hotness=signal.hotness,
                why_now=signal.why_now,
                summary=signal.summary,
                draft=signal.draft,
                confidence=signal.confidence_score,
                primary_url=publication.url,
                primary_source=None,
                other_sources=0,
                published_at=publication.published_at,
            )
            for signal, publication in {s.id: (s, p) for s, p in rows}.values()
        ]

        digest = build_digest(
            views,
            role=ROLE_NAME,
            min_hotness=35.0,
            limit=5,
            period_hours=period_hours,
        )

        row = Digest(title=digest.title, target_role_id=role.id)
        session.add(row)
        await session.flush()
        for item in digest.items:
            session.add(DigestSignal(digest_id=row.id, signal_id=item.signal_id))
        await session.commit()

    return {
        "digest_id": str(row.id),
        "title": digest.title,
        "items": [s.headline for s in digest.items],
        "markdown": digest.markdown,
    }


async def main(limit: int, use_llm: bool, period_hours: int, skip_scrape: bool) -> None:
    report: dict = {}
    if not skip_scrape:
        report["scrape"] = (await scrape()).as_dict()

    report["embed"] = await embed_pending()
    report["cluster"] = await cluster_new()
    cards = await build_signals(use_llm, limit)
    report["signals"] = [
        {k: v for k, v in card.items() if k not in {"summary", "draft"}}
        for card in cards
    ]
    report["digest"] = await save_digest(period_hours)

    print(json.dumps(report, ensure_ascii=False, indent=2, default=str))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--limit", type=int, default=40)
    parser.add_argument("--no-llm", action="store_true")
    parser.add_argument("--period-hours", type=int, default=720)
    parser.add_argument("--skip-scrape", action="store_true")
    args = parser.parse_args()

    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)-7s | %(name)s | %(message)s",
    )
    asyncio.run(
        main(args.limit, not args.no_llm, args.period_hours, args.skip_scrape)
    )
