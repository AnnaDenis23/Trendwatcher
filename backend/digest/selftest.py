"""Проверка сборки дайджеста на синтетических сигналах.

Запуск: python -m backend.digest.selftest
"""

from __future__ import annotations

from datetime import UTC, datetime, timedelta

from backend.digest.builder import DigestSignalView, build_digest
from backend.models.signals import Category

NOW = datetime.now(UTC)


def _demo_signals() -> list[DigestSignalView]:
    return [
        DigestSignalView(
            signal_id="s1",
            headline="Регулятор ужесточает требования к идентификации при переводах",
            category=Category.REGULATION,
            hotness=84.0,
            why_now="Новые требования вступают в силу в ближайшие месяцы, "
            "затрагивают все каналы дистанционного обслуживания.",
            summary="Вводятся дополнительные проверки при переводах между счетами "
            "разных банков, часть операций требует повторного подтверждения.",
            draft="Оценить воронку переводов: сколько операций попадёт под "
            "повторное подтверждение и какой отток это даёт.",
            confidence=0.78,
            primary_url="https://example.ru/reg-1",
            primary_source="Первоисточник",
            other_sources=2,
            published_at=NOW - timedelta(hours=3),
        ),
        DigestSignalView(
            signal_id="s2",
            headline="Банк и маркетплейс запускают оплату частями в приложении",
            category=Category.PARTNERSHIP,
            hotness=71.5,
            why_now="Партнёрство закрывает сценарий покупки прямо в маркетплейсе, "
            "где конкуренты пока не дают рассрочку.",
            summary="Совместный продукт объединяет карту банка и чекаут "
            "маркетплейса: доля оплаты частями оформляется в один шаг.",
            draft="Сравнить с нашими условиями рассрочки на чекауте и посчитать "
            "экономику субсидирования процента.",
            confidence=0.52,
            primary_url="https://example.ru/case-2",
            primary_source="Первоисточник",
            other_sources=0,
            published_at=NOW - timedelta(hours=9),
        ),
        DigestSignalView(
            signal_id="s3",
            headline="Подписка на сервис банка меняет условия без переоформления",
            category=Category.UX_MECHANICS,
            hotness=48.0,
            why_now="Механика снижает отток при изменении тарифов: клиент "
            "автоматически переходит на новый набор услуг.",
            summary="Изменение состава подписки предлагается как смена "
            "условий с уведомлением за N дней, без повторной активации.",
            draft="Проверить, можно ли повторить механику для страховых "
            "пакетов без правок в биллинге.",
            confidence=0.44,
            primary_url="https://example.ru/ux-3",
            primary_source="Первоисточник",
            other_sources=1,
            published_at=NOW - timedelta(hours=14),
        ),
        DigestSignalView(
            signal_id="s4",
            headline="Рост BNPL-сегмента ускоряется в третьем квартале",
            category=Category.MARKET,
            hotness=32.0,
            why_now="Рынок растёт быстрее ожиданий, но данных мало для решения.",
            summary="Аналитики оценивают рост сегмента покупок в рассрочку.",
            draft="Пока только наблюдение, отдельного действия не требует.",
            confidence=0.35,
            primary_url="https://example.ru/market-4",
            primary_source="Обзор рынка",
            other_sources=0,
            published_at=NOW - timedelta(hours=20),
        ),
        DigestSignalView(
            signal_id="s5",
            headline="Нерелевантная публикация",
            category=Category.NONE,
            hotness=0.0,
            why_now="-",
            summary="-",
            draft="-",
            confidence=0.1,
            primary_url=None,
            primary_source=None,
            other_sources=0,
            published_at=NOW - timedelta(hours=1),
        ),
    ]


def main() -> None:
    digest = build_digest(_demo_signals(), role="retail_product_manager")
    print(digest.markdown)
    print()
    print(f"items={len(digest.items)} titles={[s.signal_id for s in digest.items]}")


if __name__ == "__main__":
    main()
