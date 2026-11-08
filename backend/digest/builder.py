"""Сборка дайджеста из сигналов.

Берёт свежие сигналы выше порога, ранжирует, режет по категориям под роль
и формирует markdown, который сразу можно отправить команде.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import UTC, datetime, timedelta

from backend.models.signals import Category

DEFAULT_MIN_HOTNESS = 35.0
DEFAULT_PERIOD_HOURS = 24
DEFAULT_LIMIT = 5

CATEGORY_TITLES: dict[Category, str] = {
    Category.REGULATION: "Регулирование",
    Category.BANKING_PRODUCT: "Банковские продукты",
    Category.PAYMENT_SERVICE: "Платёжные сервисы",
    Category.UX_MECHANICS: "UX-механики",
    Category.PARTNERSHIP: "Партнёрства",
    Category.MARKET: "Рынок",
    Category.BANK: "Банки",
}

ROLE_CATEGORY_PRIORITY: dict[str, list[Category]] = {
    "retail_product_manager": [
        Category.BANKING_PRODUCT,
        Category.UX_MECHANICS,
        Category.PAYMENT_SERVICE,
        Category.PARTNERSHIP,
        Category.REGULATION,
        Category.MARKET,
    ],
    "competitor_analyst": [
        Category.PARTNERSHIP,
        Category.BANKING_PRODUCT,
        Category.BANK,
        Category.PAYMENT_SERVICE,
        Category.MARKET,
        Category.REGULATION,
    ],
}


@dataclass(slots=True)
class DigestSignalView:
    signal_id: str
    headline: str
    category: Category
    hotness: float
    why_now: str
    summary: str
    draft: str
    confidence: float
    primary_url: str | None
    primary_source: str | None
    other_sources: int
    published_at: datetime | None


@dataclass(slots=True)
class BuiltDigest:
    title: str
    target_role: str
    period_from: datetime
    period_to: datetime
    items: list[DigestSignalView]
    markdown: str


def select_signals(
    signals: list[DigestSignalView],
    *,
    min_hotness: float = DEFAULT_MIN_HOTNESS,
    limit: int = DEFAULT_LIMIT,
    role: str | None = None,
    now: datetime | None = None,
    period_hours: int = DEFAULT_PERIOD_HOURS,
) -> list[DigestSignalView]:
    """Отбирает сигналы для дайджеста: окно, порог, приоритет категорий роли."""
    now = now or datetime.now(UTC)
    cutoff = now - timedelta(hours=period_hours)
    priority = ROLE_CATEGORY_PRIORITY.get(role or "", [])

    def role_rank(signal: DigestSignalView) -> int:
        try:
            return priority.index(signal.category)
        except ValueError:
            return len(priority)

    fresh = [
        s
        for s in signals
        if s.category is not Category.NONE
        and s.hotness >= min_hotness
        and (s.published_at is None or _aware(s.published_at) >= cutoff)
    ]
    fresh.sort(key=lambda s: (role_rank(s), -s.hotness))
    return fresh[:limit]


def _aware(value: datetime) -> datetime:
    return value if value.tzinfo else value.replace(tzinfo=UTC)


def build_digest(
    signals: list[DigestSignalView],
    *,
    role: str = "retail_product_manager",
    role_title: str = "продуктовая команда розничного банка",
    min_hotness: float = DEFAULT_MIN_HOTNESS,
    limit: int = DEFAULT_LIMIT,
    period_hours: int = DEFAULT_PERIOD_HOURS,
    now: datetime | None = None,
) -> BuiltDigest:
    """Формирует дайджест: отбор, группировка, markdown."""
    now = now or datetime.now(UTC)
    selected = select_signals(
        signals,
        min_hotness=min_hotness,
        limit=limit,
        role=role,
        now=now,
        period_hours=period_hours,
    )

    period_from = now - timedelta(hours=period_hours)
    date_label = now.strftime("%d.%m.%Y")
    title = f"Дайджест финтех-сигналов — {date_label}"

    lines: list[str] = [f"# {title}", ""]
    lines.append(f"Для: {role_title} · период: последние {period_hours} ч · сигналов: {len(selected)}")

    if not selected:
        lines += ["", "_За период нет сигналов выше порога важности. "
                  "Это тоже результат: шум отфильтрован, важного не произошло._"]
    else:
        top = selected[0]
        lines += [
            "",
            f"**Главное:** {top.headline} (важность {top.hotness:.0f}/100, "
            f"{CATEGORY_TITLES.get(top.category, top.category.value)}).",
            "",
            "---",
        ]
        for index, signal in enumerate(selected, start=1):
            lines += _render_item(index, signal)

    lines += ["", "---", "", _footnote(len(selected), min_hotness, period_hours)]

    return BuiltDigest(
        title=title,
        target_role=role,
        period_from=period_from,
        period_to=now,
        items=selected,
        markdown="\n".join(lines),
    )


def _render_item(index: int, signal: DigestSignalView) -> list[str]:
    category = CATEGORY_TITLES.get(signal.category, signal.category.value)
    confidence_label = _confidence_label(signal.confidence)
    block = [
        "",
        f"## {index}. {signal.headline}",
        "",
        f"**Важность:** {signal.hotness:.0f}/100 · **Категория:** {category} · "
        f"**Уверенность:** {confidence_label}",
        "",
        f"**Почему сейчас.** {signal.why_now.strip()}",
        "",
        f"**Суть.** {signal.summary.strip()}",
        "",
        f"**Что делать.** {signal.draft.strip()}",
        "",
    ]

    if signal.primary_url:
        sources = f"[{signal.primary_source or 'первоисточник'}]({signal.primary_url})"
        if signal.other_sources:
            sources += f" · ещё {signal.other_sources} публикаций в кластере"
        block.append(f"**Источник:** {sources}")
    block.append("")
    return block


def _confidence_label(value: float) -> str:
    if value >= 0.7:
        return f"высокая ({value:.2f})"
    if value >= 0.45:
        return f"средняя ({value:.2f})"
    return f"низкая ({value:.2f}) — есть риск единичного источника"


def _footnote(count: int, min_hotness: float, period_hours: int) -> str:
    return (
        f"_Методика: сигнал попадает в дайджест при важности ≥ {min_hotness:.0f} из 100 "
        f"за последние {period_hours} ч. Важность складывается из свежести, числа "
        "независимых источников, надёжности издания, значимости категории и оценки "
        "релевантности моделью; перепечатки штрафуются. Уверенность показывает, "
        "насколько сигнал подтверждён независимыми источниками._"
    )
