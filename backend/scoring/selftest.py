"""Проверка скоринга на данных демо-батча.

Запуск: python -m backend.scoring.selftest
"""

from __future__ import annotations

from datetime import UTC, datetime, timedelta

from backend.models.signals import Category
from backend.scoring import ClusterFacts, score_signal


def _case(
    name: str,
    *,
    category: Category,
    relevance: float,
    hours: float,
    sources: int,
    members: int,
    duplicates: int,
    reliability: float,
) -> None:
    facts = ClusterFacts(
        published_at=datetime.now(UTC) - timedelta(hours=hours),
        member_count=members,
        independent_source_count=sources,
        mean_reliability=reliability,
        duplicate_count=duplicates,
    )
    result = score_signal(category=category, llm_relevance=relevance, facts=facts)
    print(
        f"{name:<34} hotness={result.hotness:6.1f}  confidence={result.confidence:.2f}  "
        f"penalty={result.reprint_penalty:.3f}"
    )


def main() -> None:
    _case(
        "Регуляторка, 3 источника, свежая",
        category=Category.REGULATION,
        relevance=0.9,
        hours=2,
        sources=3,
        members=4,
        duplicates=1,
        reliability=8.5,
    )
    _case(
        "Один источник, сутки",
        category=Category.BANKING_PRODUCT,
        relevance=0.7,
        hours=24,
        sources=1,
        members=1,
        duplicates=0,
        reliability=7.0,
    )
    _case(
        "Чистый перепечаточный кластер",
        category=Category.PARTNERSHIP,
        relevance=0.6,
        hours=6,
        sources=1,
        members=5,
        duplicates=4,
        reliability=6.5,
    )
    _case(
        "Шум (спорт), категория NONE",
        category=Category.NONE,
        relevance=0.05,
        hours=1,
        sources=1,
        members=1,
        duplicates=0,
        reliability=7.5,
    )


if __name__ == "__main__":
    main()
