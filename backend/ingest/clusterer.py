"""Кластеризация публикаций по косинусному сходству.

Идемпотентно: публикация, уже попавшая в кластер, повторно не обрабатывается,
поэтому второй запуск не раздувает кластеры.
"""

from __future__ import annotations

import logging

import numpy as np
from sqlalchemy import select

from backend.core.database import database
from backend.models.cluster_items import ClusterItem
from backend.models.publication_clusters import PublicationCluster
from backend.models.raw_publications import RawPublication

logger = logging.getLogger(__name__)

SIMILARITY_THRESHOLD = 0.85


async def cluster_new(minutes_window: int = 60 * 24 * 30) -> dict[str, int]:
    """Склеивает дубли и перепечатки среди некластеризованных публикаций."""
    async with database.get_session() as session:
        clustered_ids = set(
            (await session.execute(select(ClusterItem.publication_id))).scalars().all()
        )

        rows = (
            await session.execute(
                select(RawPublication)
                .where(RawPublication.embedded.isnot(None))
                .order_by(RawPublication.published_at.desc())
            )
        ).scalars().all()

        fresh = [p for p in rows if p.id not in clustered_ids]
        existing = [p for p in rows if p.id in clustered_ids]

        if not fresh:
            logger.info("Некластеризованных публикаций нет")
            return {"новых_в_кластеры": 0, "создано_кластеров": 0, "склеено": 0}

        reference = np.array([p.embedded for p in existing], dtype=np.float32)
        reference_primary = {}
        if existing:
            pairs = (
                await session.execute(
                    select(ClusterItem.publication_id, ClusterItem.cluster_id).where(
                        ClusterItem.is_primary.is_(True)
                    )
                )
            ).all()
            reference_primary = {pid: cid for pid, cid in pairs}

        created_clusters = 0
        glued = 0

        for publication in fresh:
            vector = np.array(publication.embedded, dtype=np.float32)

            if reference.size:
                scores = reference @ vector
                best = int(np.argmax(scores))
                if scores[best] >= SIMILARITY_THRESHOLD:
                    target_cluster = reference_primary.get(existing[best].id)
                    if target_cluster:
                        session.add(
                            ClusterItem(
                                cluster_id=target_cluster,
                                publication_id=publication.id,
                                is_primary=False,
                            )
                        )
                        reference = np.vstack([reference, vector])
                        existing.append(publication)
                        glued += 1
                        continue

            cluster = PublicationCluster(primary_publication_id=publication.id)
            session.add(cluster)
            await session.flush()
            session.add(
                ClusterItem(
                    cluster_id=cluster.id,
                    publication_id=publication.id,
                    is_primary=True,
                )
            )
            reference_primary[publication.id] = cluster.id
            reference = vector[np.newaxis, :] if reference.size == 0 else np.vstack(
                [reference, vector]
            )
            existing.append(publication)
            created_clusters += 1

        await session.commit()

    result = {
        "новых_в_кластеры": len(fresh),
        "создано_кластеров": created_clusters,
        "склеено": glued,
    }
    logger.info("Кластеризация: %s", result)
    return result
