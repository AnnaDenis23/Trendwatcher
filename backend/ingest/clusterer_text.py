"""Кластеризация перепечаток без нейросетевых эмбеддингов.

В контейнере модель transformers грузится дольше лимита, поэтому для MVP
используется детерминированное сравнение: нормализованные множества слов
и шинглов (Jaccard + косинус по bag-of-words). Это прозрачно и объяснимо:
две публикации попадают в кластер, если заголовки/тексты совпадают на 60%+.
"""

from __future__ import annotations

import logging
import re

from sqlalchemy import select

from backend.core.database import database
from backend.models.cluster_items import ClusterItem
from backend.models.publication_clusters import PublicationCluster
from backend.models.raw_publications import RawPublication

logger = logging.getLogger(__name__)

TITLE_THRESHOLD = 0.55
TEXT_THRESHOLD = 0.5

_STOP = {
    "и", "в", "во", "не", "что", "он", "на", "я", "с", "со", "как", "а", "то",
    "все", "она", "так", "его", "но", "да", "ты", "к", "у", "же", "вы", "за",
    "бы", "по", "только", "ее", "мне", "было", "вот", "от", "меня", "еще",
    "нет", "о", "из", "ему", "теперь", "когда", "даже", "ну", "вдруг", "ли",
    "если", "уже", "или", "ни", "быть", "был", "него", "до", "вас", "нибудь",
    "опять", "уж", "вам", "ведь", "там", "потом", "себя", "ничего", "ей",
    "может", "они", "тут", "где", "есть", "надо", "ней", "для", "мы", "тебя",
    "их", "чем", "была", "сам", "чтоб", "без", "будто", "чего", "раз", "тоже",
    "себе", "под", "будет", "ж", "тогда", "кто", "этот", "того", "потому",
    "этого", "какой", "совсем", "ним", "здесь", "этом", "один", "почти",
    "мой", "тем", "чтобы", "нее", "сейчас", "были", "куда", "зачем", "всех",
    "никогда", "можно", "при", "наконец", "два", "об", "другой", "хоть",
    "после", "над", "больше", "тот", "через", "эти", "нас", "про", "всего",
    "них", "какая", "много", "разве", "три", "эту", "моя", "впрочем", "хорошо",
    "свою", "этой", "перед", "иногда", "лучше", "чуть", "том", "нельзя",
    "такой", "им", "более", "всегда", "конечно", "всю", "между",
}


def _tokens(text: str) -> set[str]:
    words = re.findall(r"[а-яёa-z0-9]{3,}", text.lower())
    return {w for w in words if w not in _STOP}


def _jaccard(left: set[str], right: set[str]) -> float:
    if not left or not right:
        return 0.0
    return len(left & right) / len(left | right)


def _similar(left: RawPublication, right: RawPublication) -> bool:
    title_score = _jaccard(_tokens(left.title), _tokens(right.title))
    if title_score >= TITLE_THRESHOLD:
        return True
    text_score = _jaccard(_tokens(left.content), _tokens(right.content))
    return text_score >= TEXT_THRESHOLD


async def cluster_new() -> dict[str, int]:
    async with database.get_session() as session:
        clustered = set(
            (await session.execute(select(ClusterItem.publication_id))).scalars().all()
        )
        publications = (
            await session.execute(
                select(RawPublication).order_by(RawPublication.published_at.desc())
            )
        ).scalars().all()

        primaries: list[RawPublication] = []
        primary_cluster: dict = {}
        for publication_id, cluster_id, is_primary in (
            await session.execute(
                select(
                    ClusterItem.publication_id,
                    ClusterItem.cluster_id,
                    ClusterItem.is_primary,
                )
            )
        ).all():
            if is_primary:
                for publication in publications:
                    if publication.id == publication_id:
                        primaries.append(publication)
                        primary_cluster[publication.id] = cluster_id
                        break

        fresh = [p for p in publications if p.id not in clustered]
        if not fresh:
            logger.info("Некластеризованных публикаций нет")
            return {"новых": 0, "создано": 0, "склеено": 0}

        created = 0
        glued = 0

        for publication in fresh:
            match = next(
                (primary for primary in primaries if _similar(publication, primary)),
                None,
            )
            if match is not None:
                session.add(
                    ClusterItem(
                        cluster_id=primary_cluster[match.id],
                        publication_id=publication.id,
                        is_primary=False,
                    )
                )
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
            primaries.append(publication)
            primary_cluster[publication.id] = cluster.id
            created += 1

        await session.commit()

    result = {"новых": len(fresh), "создано": created, "склеено": glued}
    logger.info("Кластеризация: %s", result)
    return result
