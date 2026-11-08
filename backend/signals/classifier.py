"""Классификация по заголовку с проверкой границы слова."""

from __future__ import annotations

import logging
import re

from sqlalchemy import select

from backend.core.database import database
from backend.models.cluster_items import ClusterItem
from backend.models.raw_publications import RawPublication
from backend.models.signals import Category, Signal

logger = logging.getLogger(__name__)

FINTECH_STEMS = (
    "банк", "цб", "регулятор", "сбп", "карт", "платёж", "платёжн",
    "кредит", "ипотек", "вклад", "депозит", "рассрочк", "bnpl", "финтех",
    "эквайринг", "перевод", "кошел", "нспк", "биометр", "идентификац",
    "кэшбэк", "кэшбек", "подписк", "маркетплейс", "скоринг", "антифрод",
    "крипто", "цифров", "финанс", "ставк", "счёт", "счет",
)

CATEGORY_STEMS: list[tuple[Category, tuple[str, ...]]] = [
    (
        Category.REGULATION,
        ("регулятор", "цб", "центробанк", "закон", "требовани", "лиценз",
         "надзор", "поправк", "законодател", "санкц"),
    ),
    (
        Category.PARTNERSHIP,
        ("партнёрств", "партнерств", "совместн", "альянс", "интеграц", "соглашени"),
    ),
    (
        Category.PAYMENT_SERVICE,
        ("сбп", "платёж", "платёжн", "qr", "эквайринг", "перевод", "нспк",
         "кошел", "транзакц"),
    ),
    (
        Category.UX_MECHANICS,
        ("приложени", "интерфейс", "пользовател", "сценарий", "подписк",
         "онбординг", "механик", "сбой"),
    ),
    (
        Category.BANKING_PRODUCT,
        ("вклад", "депозит", "кредит", "ипотек", "рассрочк", "кэшбэк",
         "кэшбек", "карт", "ставк", "счёт", "счет"),
    ),
    (
        Category.MARKET,
        ("рынок", "доля", "сегмент", "квартал", "аналитик", "исследован"),
    ),
]

STRICT: dict[Category, tuple[str, ...]] = {
    Category.REGULATION: ("регулятор", "цб", "центробанк", "закон", "требовани",
                          "лиценз", "надзор"),
    Category.PARTNERSHIP: ("партнёрств", "партнерств", "совместн", "альянс",
                           "интеграц", "соглашени"),
    Category.PAYMENT_SERVICE: ("сбп", "платёж", "платёжн", "эквайринг",
                               "перевод", "нспк", "qr"),
    Category.UX_MECHANICS: ("приложени", "интерфейс", "пользовател", "подписк",
                            "онбординг", "механик", "сбой"),
    Category.BANKING_PRODUCT: ("вклад", "депозит", "кредит", "ипотек",
                               "рассрочк", "кэшбэк", "кэшбек", "карт", "ставк"),
    Category.MARKET: ("рынок", "доля", "сегмент", "квартал", "аналитик"),
}


def _starts(text: str, stem: str) -> bool:
    return re.search(rf"(?:^|[^\w]){re.escape(stem)}\w*", text) is not None


def _hits(text: str, stems: tuple[str, ...]) -> list[str]:
    lowered = text.lower()
    return [stem for stem in stems if _starts(lowered, stem)]


def classify(title: str) -> tuple[Category, float]:
    lowered = title.lower()
    if not _hits(lowered, FINTECH_STEMS):
        return Category.NONE, 0.0
    for category, stems in CATEGORY_STEMS:
        if _hits(lowered, stems):
            strong = _hits(lowered, STRICT.get(category, ()))
            return category, min(0.92, 0.5 + 0.1 * len(strong))
    return Category.NONE, 0.0


async def reclassify() -> dict[str, int]:
    """Пересчитывает категории существующих сигналов по заголовку первоисточника."""
    updated = removed = 0
    async with database.get_session() as session:
        signals = (await session.execute(select(Signal))).scalars().all()
        for signal in signals:
            publication = (
                await session.execute(
                    select(RawPublication)
                    .join(ClusterItem, ClusterItem.publication_id == RawPublication.id)
                    .where(
                        ClusterItem.cluster_id == signal.cluster_id,
                        ClusterItem.is_primary.is_(True),
                    )
                )
            ).scalars().first()
            if publication is None:
                continue
            category, _ = classify(publication.title)
            signal.category = category
            updated += 1
            if category is Category.NONE:
                removed += 1
        await session.commit()
    logger.info("Пересчитано сигналов: %d, шум: %d", updated, removed)
    return {"обновлено": updated, "шум": removed}
