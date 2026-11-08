"""Эмбеддинги публикаций через cointegrated/rubert-tiny2 (312 измерений).

Модель берётся из локального кэша HuggingFace, без обращения в сеть.
"""

from __future__ import annotations

import logging

from sqlalchemy import select

from backend.core.database import database
from backend.models.raw_publications import RawPublication

logger = logging.getLogger(__name__)

MODEL_NAME = "cointegrated/rubert-tiny2"
BATCH_SIZE = 32
MAX_CHARS = 1000

_model = None


def _get_model():
    global _model
    if _model is None:
        from sentence_transformers import SentenceTransformer

        logger.info("Загружаю модель %s", MODEL_NAME)
        _model = SentenceTransformer(MODEL_NAME, local_files_only=True)
        logger.info("Модель загружена, размерность: %d", _model.get_sentence_embedding_dimension())
    return _model


async def embed_pending(limit: int = 500) -> int:
    """Считает эмбеддинги для публикаций, у которых их нет."""
    model = _get_model()

    async with database.get_session() as session:
        stmt = (
            select(RawPublication)
            .where(RawPublication.embedded.is_(None))
            .limit(limit)
        )
        publications = (await session.execute(stmt)).scalars().all()
        if not publications:
            logger.info("Новых публикаций для векторизации нет")
            return 0

        logger.info("Векторизую %d публикаций", len(publications))
        texts = [
            ((p.title or "") + ". " + (p.content or ""))[:MAX_CHARS]
            for p in publications
        ]
        vectors = model.encode(
            texts,
            batch_size=BATCH_SIZE,
            normalize_embeddings=True,
            show_progress_bar=False,
        )
        for publication, vector in zip(publications, vectors, strict=True):
            publication.embedded = vector.tolist()
        await session.commit()

    logger.info("Готово: %d векторов", len(publications))
    return len(publications)
