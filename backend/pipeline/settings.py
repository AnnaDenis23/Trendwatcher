"""Конфигурация профиля конвейера.

PIPELINE_MODE=inline — без брокера (защита MVP), kafka — боевой режим.
"""

from __future__ import annotations

import enum
from pathlib import Path

from pydantic import BaseModel

RAW_DIR = Path(__file__).resolve().parent.parent.parent / "data" / "raw"


class PipelineMode(str, enum.Enum):
    INLINE = "inline"
    KAFKA = "kafka"


class LLMSettings(BaseModel):
    temperature: float = 0.1
    model: str = "GigaChat-2"
    max_retries: int = 2


class IngestSettings(BaseModel):
    keywords: tuple[str, ...] = (
        "банк", "банков", "платёж", "платеж", "карт", "сбп", "эквайринг",
        "кредит", "ипотек", "вклад", "депозит", "рассрочк", "bnpl",
        "финтех", "необанк", "цифров", "биометр", "идентификац", "цб",
        "цб рф", "медиатор", "токен", "подписк", "кэшбэк", "пеймент",
        "нспк", "маркетплейс", "скоринг", "антифрод", "pi-", "открыт",
    )
    min_content_chars: int = 150
    max_content_chars: int = 4000


class ScoringSettings(BaseModel):
    min_hotness_for_digest: float = 35.0
    digest_period_hours: int = 24
    digest_limit: int = 5


class PipelineSettings(BaseModel):
    mode: PipelineMode = PipelineMode.INLINE
    bootstrap: str = "127.0.0.1:29092"
    group_prefix: str = "tw-dev"
    max_retries: int = 3
    llm: LLMSettings = LLMSettings()
    ingest: IngestSettings = IngestSettings()
    scoring: ScoringSettings = ScoringSettings()
