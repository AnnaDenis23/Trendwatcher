"""Скрапер RSS с тематическим фильтром и причиной отбраковки.

Отличается от web-scraper/scraper.py тем, что не глушит шум молча:
каждая отброшенная публикация получает noise_reason и попадает в отчёт,
а рабочий код использует async with и aware-даты.
"""

from __future__ import annotations

import asyncio
import logging
from dataclasses import dataclass, field
from datetime import UTC, datetime

import feedparser
import httpx
from bs4 import BeautifulSoup
from sqlalchemy import select

from backend.core.database import database
from backend.models.raw_publications import RawPublication
from backend.models.sources import Source, SourceType
from backend.pipeline.settings import PipelineSettings
from backend.pipeline.workers import noise_reason

logger = logging.getLogger(__name__)

REQUEST_TIMEOUT = 15.0
DELAY_BETWEEN_REQUEST = 0.7
MAX_PER_SOURCE = 60


@dataclass(slots=True)
class ScrapeReport:
    per_source: dict[str, dict[str, int]] = field(default_factory=dict)
    added: int = 0
    duplicates: int = 0
    noise: list[dict[str, str]] = field(default_factory=list)

    def as_dict(self) -> dict:
        return {
            "добавлено": self.added,
            "дубликатов_по_url": self.duplicates,
            "отброшено_как_шум": len(self.noise),
            "по_источникам": self.per_source,
            "примеры_шума": self.noise[:10],
        }


def _clean(html: str) -> str:
    return BeautifulSoup(html, "html.parser").get_text(separator=" ", strip=True)


def _parse_date(entry: dict) -> datetime:
    for key in ("published_parsed", "updated_parsed"):
        parsed = entry.get(key)
        if parsed:
            try:
                return datetime(*parsed[:6], tzinfo=UTC)
            except (ValueError, TypeError):
                break
    return datetime.now(UTC)


async def scrape(report: ScrapeReport | None = None) -> ScrapeReport:
    settings = PipelineSettings()
    report = report or ScrapeReport()

    async with database.get_session() as session:
        sources = (
            (await session.execute(select(Source).where(Source.source_type == SourceType.RSS)))
            .scalars()
            .all()
        )
        logger.info("RSS-источников: %d", len(sources))

        async with httpx.AsyncClient(
            timeout=REQUEST_TIMEOUT,
            follow_redirects=True,
            headers={"User-Agent": "Mozilla/5.0 (compatible; Trendwatcher/0.2)"},
        ) as client:
            for source in sources:
                stats = {"получено": 0, "добавлено": 0, "шум": 0, "дубли": 0}
                url = source.api_url or source.url
                try:
                    response = await client.get(url)
                    response.raise_for_status()
                    feed = feedparser.parse(response.content)
                except Exception as exc:  # noqa: BLE001
                    logger.warning("Источник %s недоступен: %s", source.name, exc)
                    report.per_source[source.name] = stats
                    continue

                for entry in feed.entries[:MAX_PER_SOURCE]:
                    stats["получено"] += 1
                    title = (entry.get("title") or "").strip()
                    if not title:
                        continue
                    raw = entry.get("summary") or ""
                    if not raw and entry.get("content"):
                        raw = entry["content"][0].get("value", "")
                    content = _clean(raw)
                    link = (entry.get("link") or "")[:250]
                    if not link:
                        continue

                    reason = noise_reason(
                        title, content, settings.ingest.keywords,
                        settings.ingest.min_content_chars,
                    )
                    if reason:
                        stats["шум"] += 1
                        report.noise.append(
                            {"источник": source.name, "заголовок": title[:90], "причина": reason}
                        )
                        continue

                    exists = (
                        await session.execute(
                            select(RawPublication.id).where(RawPublication.url == link)
                        )
                    ).scalar_one_or_none()
                    if exists:
                        stats["дубли"] += 1
                        report.duplicates += 1
                        continue

                    session.add(
                        RawPublication(
                            source_id=source.id,
                            title=title[:500],
                            content=content[: settings.ingest.max_content_chars],
                            url=link,
                            published_at=_parse_date(entry),
                        )
                    )
                    stats["добавлено"] += 1
                    report.added += 1

                report.per_source[source.name] = stats
                logger.info(
                    "%s: получено %d, добавлено %d, шум %d",
                    source.name, stats["получено"], stats["добавлено"], stats["шум"],
                )
                await asyncio.sleep(DELAY_BETWEEN_REQUEST)

        await session.commit()

    return report
