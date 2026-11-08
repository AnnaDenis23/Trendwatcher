"""Скоринг важности сигнала и уверенности.

hotness 0-100 раскладывается на факторы, которые UI показывает в карточке.
LLM даёт только смысловую релевантность r; всё остальное считается детерминированно,
чтобы оценка была объяснимой и воспроизводимой.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import UTC, datetime

from backend.models.signals import Category

CATEGORY_IMPACT: dict[Category, float] = {
    Category.REGULATION: 1.0,
    Category.PARTNERSHIP: 0.8,
    Category.BANKING_PRODUCT: 0.8,
    Category.PAYMENT_SERVICE: 0.7,
    Category.UX_MECHANICS: 0.6,
    Category.BANK: 0.5,
    Category.MARKET: 0.4,
    Category.NONE: 0.0,
}

FRESHNESS_WINDOW_HOURS = 72.0
CORROBORATION_TARGET = 3
WEIGHTS = {
    "freshness": 0.30,
    "corroboration": 0.20,
    "authority": 0.15,
    "impact": 0.25,
    "llm_relevance": 0.10,
}
REPRINT_PENALTY_K = 0.15


@dataclass(slots=True)
class ClusterFacts:
    """Факты о кластере, собранные из БД перед скорингом."""

    published_at: datetime | None
    member_count: int
    independent_source_count: int
    mean_reliability: float
    duplicate_count: int = 0

    @property
    def duplicate_ratio(self) -> float:
        if self.member_count <= 0:
            return 0.0
        return self.duplicate_count / self.member_count


@dataclass(slots=True)
class HotnessBreakdown:
    freshness: float
    corroboration: float
    authority: float
    impact: float
    llm_relevance: float
    reprint_penalty: float
    hotness: float
    confidence: float
    weights: dict[str, float] = field(default_factory=lambda: dict(WEIGHTS))

    def as_dict(self) -> dict[str, float | dict[str, float]]:
        return {
            "freshness": round(self.freshness, 4),
            "corroboration": round(self.corroboration, 4),
            "authority": round(self.authority, 4),
            "impact": round(self.impact, 4),
            "llm_relevance": round(self.llm_relevance, 4),
            "reprint_penalty": round(self.reprint_penalty, 4),
            "hotness": round(self.hotness, 2),
            "confidence": round(self.confidence, 3),
            "weights": self.weights,
        }


def _clamp(value: float, low: float = 0.0, high: float = 1.0) -> float:
    return max(low, min(high, value))


def _freshness(published_at: datetime | None, now: datetime) -> float:
    if published_at is None:
        return 0.3
    published = published_at if published_at.tzinfo else published_at.replace(tzinfo=UTC)
    age_hours = max(0.0, (now - published).total_seconds() / 3600.0)
    return _clamp(1.0 - age_hours / FRESHNESS_WINDOW_HOURS)


def score_signal(
    *,
    category: Category,
    llm_relevance: float,
    facts: ClusterFacts,
    now: datetime | None = None,
) -> HotnessBreakdown:
    """Считает hotness 0-100 и confidence 0-1 с разложением по факторам."""
    now = now or datetime.now(UTC)

    freshness = _freshness(facts.published_at, now)
    corroboration = _clamp(
        (facts.independent_source_count - 1) / CORROBORATION_TARGET
    )
    authority = _clamp(facts.mean_reliability / 10.0)
    impact = CATEGORY_IMPACT.get(category, 0.0)
    relevance = _clamp(llm_relevance)
    penalty = REPRINT_PENALTY_K * _clamp(facts.duplicate_ratio)

    weighted = (
        WEIGHTS["freshness"] * freshness
        + WEIGHTS["corroboration"] * corroboration
        + WEIGHTS["authority"] * authority
        + WEIGHTS["impact"] * impact
        + WEIGHTS["llm_relevance"] * relevance
    )
    hotness = 100.0 * _clamp(weighted - penalty, 0.0, 1.0)

    confidence = _clamp(
        0.5 * _clamp(facts.independent_source_count / CORROBORATION_TARGET)
        + 0.3 * authority
        + 0.2 * (1.0 - abs(0.5 - relevance) * 2.0)
    )

    return HotnessBreakdown(
        freshness=freshness,
        corroboration=corroboration,
        authority=authority,
        impact=impact,
        llm_relevance=relevance,
        reprint_penalty=penalty,
        hotness=hotness,
        confidence=confidence,
    )
