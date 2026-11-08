"""Генерация карточек сигнала.

Основной путь — GigaChat с жёсткой JSON-схемой и валидацией.
Резервный путь — детерминированный разбор текста для локального запуска
без LLM: карточка строится правилами, но данные берутся из реальной публикации.
"""

from __future__ import annotations

import json
import logging
import re
from dataclasses import dataclass
from pathlib import Path

from backend.models.signals import Category

logger = logging.getLogger(__name__)

PROMPT_PATH = Path(__file__).resolve().parent / "prompt.txt"
CA_BUNDLE = Path(__file__).resolve().parent.parent.parent / "signal-service" / "Russian_Trusted_Root_CA.cer"

CATEGORY_KEYWORDS: dict[Category, tuple[str, ...]] = {
    Category.REGULATION: (
        "регулятор", "центробанк", "цб рф", "банк россии", "закон", "требован",
        "лиценз", "надзор", "идентификац", "законодатель", "поправк",
    ),
    Category.PARTNERSHIP: ("партнёрств", "партнерств", "совместно", "альянс", "интеграц", "соглашен"),
    Category.PAYMENT_SERVICE: (
        "платёж", "платеж", "сбп", "qr", "эквайринг", "перевод", "оплат",
        "карт", "кошел", "нспк", "транзакц",
    ),
    Category.BANKING_PRODUCT: (
        "вклад", "депозит", "кредит", "ипотек", "рассрочк", "вклад", "счёт",
        "ставк", "кэшбэк", "кэшбек", "продукт", "карта",
    ),
    Category.UX_MECHANICS: (
        "приложени", "интерфейс", "пользовател", "сценарий", "подписк",
        "онбординг", "ux", "дизайн", "механик",
    ),
    Category.MARKET: ("рынок", "аналитик", "исследован", "рост", "доля", "сегмент", "квартал"),
}


@dataclass(slots=True)
class GeneratedCard:
    category: Category
    headline: str
    relevance: float
    why_now: str
    summary: str
    draft: str
    source: str


def classify(text: str) -> Category:
    lowered = text.lower()
    scores = {
        category: sum(lowered.count(word) for word in words)
        for category, words in CATEGORY_KEYWORDS.items()
    }
    best = max(scores, key=lambda key: scores[key])
    return best if scores[best] > 0 else Category.NONE


def _first_sentences(text: str, count: int = 2, limit: int = 320) -> str:
    parts = re.split(r"(?<=[.!?])\s+", text.strip())
    joined = " ".join(parts[:count]).strip()
    if len(joined) > limit:
        joined = joined[: limit - 1].rstrip() + "…"
    return joined


def fallback_card(title: str, content: str) -> GeneratedCard:
    """Карточка без LLM: категория по ключевым словам, текст — из публикации."""
    text = f"{title}\n{content}"
    category = classify(text)
    if category is Category.NONE:
        return GeneratedCard(
            category=Category.NONE,
            headline=title[:250],
            relevance=0.0,
            why_now="-",
            summary="-",
            draft="-",
            source="rules",
        )

    lower = text.lower()
    triggers = [word for words in CATEGORY_KEYWORDS.values() for word in words if word in lower]
    relevance = min(0.9, 0.45 + 0.05 * len(set(triggers)))

    why_now = (
        f"Публикация затрагивает категорию «{category.value}»; "
        f"в тексте прямо затронуты: {', '.join(sorted(set(triggers))[:4])}."
    )
    draft = (
        "Проверить, есть ли у нас аналогичный сценарий в продукте, "
        "и оценить, требует ли это изменения дорожной карты."
    )
    return GeneratedCard(
        category=category,
        headline=title.strip()[:250],
        relevance=relevance,
        why_now=why_now,
        summary=_first_sentences(content),
        draft=draft,
        source="rules",
    )


_SCHEMA_HINT = (
    "Ответь строго JSON объектом с полями: "
    "category (одна из BANKING_PRODUCT, PAYMENT_SERVICE, UX_MECHANICS, "
    "PARTNERSHIP, REGULATION, MARKET, BANK, NONE), "
    "headline (строка до 120 символов), relevance (число от 0 до 1), "
    "why_now (строка), summary (строка), draft (строка). Без markdown и пояснений."
)


def _parse_llm_json(raw: str) -> dict | None:
    raw = raw.strip()
    if raw.startswith("```"):
        raw = re.sub(r"^```[a-zA-Z]*\n?", "", raw)
        raw = re.sub(r"\n?```$", "", raw)
    match = re.search(r"\{.*\}", raw, re.DOTALL)
    if not match:
        return None
    try:
        return json.loads(match.group(0))
    except json.JSONDecodeError:
        logger.warning("Не удалось разобрать JSON модели: %s", raw[:200])
        return None


def _from_llm(data: dict) -> GeneratedCard | None:
    try:
        category = Category(str(data["category"]).strip().upper())
        headline = str(data["headline"]).strip()
        relevance = float(data.get("relevance", data.get("hotness", 0.5)))
        if relevance > 1.0:
            relevance = relevance / 100.0
        why_now = str(data["why_now"]).strip()
        summary = str(data["summary"]).strip()
        draft = str(data["draft"]).strip()
    except (KeyError, ValueError, TypeError) as exc:
        logger.warning("Некорректная карточка от модели: %s", exc)
        return None
    if not headline:
        return None
    return GeneratedCard(
        category=category,
        headline=headline[:250],
        relevance=max(0.0, min(1.0, relevance)),
        why_now=why_now,
        summary=summary,
        draft=draft,
        source="gigachat",
    )


async def generate_card(
    title: str,
    content: str,
    *,
    credentials: str | None,
    use_llm: bool = True,
) -> GeneratedCard:
    """Сначала пробует LLM, при отсутствии ключа или ошибке — правила."""
    if use_llm and credentials:
        try:
            from gigachat import GigaChat

            system = PROMPT_PATH.read_text(encoding="utf-8") if PROMPT_PATH.exists() else _SCHEMA_HINT
            system = system + "\n\n" + _SCHEMA_HINT
            ca_bundle = CA_BUNDLE if CA_BUNDLE.exists() else None
            async with GigaChat(
                credentials=credentials,
                scope="GIGACHAT_API_PERS",
                ca_bundle_file=str(ca_bundle) if ca_bundle else None,
            ) as client:
                response = await client.achat(
                    {
                        "model": "GigaChat-2",
                        "temperature": 0.1,
                        "messages": [
                            {"role": "system", "content": system},
                            {
                                "role": "user",
                                "content": f"Заголовок: {title}\n\nТекст: {content[:3000]}",
                            },
                        ],
                    }
                )
            raw = response.choices[0].message.content
            parsed = _parse_llm_json(raw)
            card = _from_llm(parsed) if parsed else None
            if card is not None:
                return card
            logger.warning("Модель вернула неразборчивый ответ, использую правила")
        except Exception as exc:  # noqa: BLE001
            logger.warning("GigaChat недоступен (%s: %s), использую правила", type(exc).__name__, exc)

    return fallback_card(title, content)
