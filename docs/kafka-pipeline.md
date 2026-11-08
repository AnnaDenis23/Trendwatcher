# Kafka-конвейер Trendwatcher: топики, сообщения, интерфейс

Это техническая часть ответа на «как подвязать всё к интерфейсу». Документ
описывает схему событий, контракты сообщений и то, как UI получает данные.

---

## 1. Зачем брокер: что меняется по сравнению с «пятью скриптами»

Сейчас: `scraper.py` → `embedder.py` → `clusterer.py` → `signal_generator.py` →
(отсутствующий) `digester.py` запускаются по очереди, каждый заново читает
таблицы SQL-запросами «всё, что не обработано». Проблемы: нельзя запустить
параллельно, нет ретраев, нет видимости, UI может только опрашивать БД.

С Kafka каждый шаг становится консьюмером и продюсером:

```
scraper  ──▶ publications.raw
embedder ◀── publications.raw        ──▶ publications.embedded
clusterer ◀─ publications.embedded   ──▶ publications.clustered
siggen   ◀── publications.clustered  ──▶ signals.created
digester ◀── signals.created         ──▶ digest.ready
```

Плюс служебный `pipeline.dlq` для сообщений, которые не удалось обработать
после N попыток.

---

## 2. Топики

| Топик | Ключ | Партиции | Retention | Продюсер | Консьюмеры |
| --- | --- | --- | --- | --- | --- |
| `publications.raw` | `sha1(url)` | 3 | 7 дней | scraper, ручной ingest через API | embedder, UI-инспектор |
| `publications.embedded` | `sha1(url)` | 3 | 7 дней | embedder | clusterer |
| `publications.clustered` | `cluster_id` | 3 | 7 дней | clusterer | signal-generator |
| `signals.created` | `signal_id` | 3 | 30 дней (compact) | signal-generator | digester, SSE-мост, Telegram-бот |
| `digest.ready` | `digest_id` | 3 | 30 дней (compact) | digester | SSE-мост, Telegram-бот, e-mail |
| `pipeline.dlq` | исходный ключ | 1 | 14 дней | любой | мониторинг |

**Почему ключ = `sha1(url)`:** Kafka гарантирует порядок только внутри
партиции. Ключ по URL даёт одинаковую партицию для одного и того же материала
и естественную идемпотентность: повторная публикация с тем же ключом либо
отбрасывается консьюмером (проверка `UNIQUE(url)`), либо перезаписывает
запись — поведение задаём явно.

**Почему `compact` для `signals.created`:** топик — журнал состояния сигналов.
Последнее значение по `signal_id` — актуальная карточка (пересчёт hotness,
ручная правка редактором). Компакция сохраняет «последнее на ключ», а новый
UI-консьюмер читает весь топик с начала и получает полный снимок — это
удобно для перезапуска фронта.

---

## 3. Контракты сообщений

Общий конверт (все топики):

```json
{
  "event_id": "evt_01J...",
  "event_type": "publication.raw",
  "occurred_at": "2026-11-06T09:12:31Z",
  "schema_version": 1,
  "trace_id": "34f1c0d2",
  "payload": { }
}
```

`payload` для каждого топика:

**`publications.raw`**
```json
{
  "publication_id": "b1e2...", "source_id": 3, "source_name": "CNews",
  "title": "...", "content": "...", "url": "https://...",
  "published_at": "2026-11-06T07:40:00Z", "word_count": 412
}
```

**`publications.embedded`**
```json
{ "publication_id": "b1e2...", "model": "cointegrated/rubert-tiny2",
  "dim": 312, "embedding_ref": "pgvector:rawpublications.embedded", "url": "https://..." }
```

В сообщении **не передаём** сам вектор (312 float ≈ 2.5 КБ на текст): кластеризатор
читает его из pgvector по `publication_id`. Брокер переносит сигнал «готово»,
а не данные. Если нужен векторный поиск вне БД — включаем передачу base64.

**`publications.clustered`**
```json
{ "cluster_id": "…", "primary_publication_id": "…",
  "members": [{"publication_id":"…","similarity":0.91,"is_primary":true}],
  "duplicate_count": 2, "independent_source_count": 2 }
```

`independent_source_count` считается по **разным `source_id`**, а не по числу
членов кластера — это важно: три перепечатки в одном издании не повышают
достоверность.

**`signals.created`**
```json
{ "signal_id": "…", "cluster_id": "…", "category": "REGULATION",
  "headline": "…", "hotness": 78.4, "hotness_breakdown": {
     "freshness": 0.86, "corroboration": 0.66, "authority": 0.82,
     "impact": 1.0, "llm_relevance": 0.79, "reprint_penalty": 0.05 },
  "why_now": "…", "summary": "…", "draft": "…",
  "confidence_score": 0.74, "sources": [
     {"url":"…","source_name":"…","reliability":8.0,"is_primary":true}] }
```

**`digest.ready`**
```json
{ "digest_id": "…", "target_role": "retail_product_manager",
  "period": {"from":"…","to":"…"}, "signal_ids": ["…","…"],
  "markdown": "# Дайджест ...", "item_count": 5 }
```

---

## 4. Гарантии и идемпотентность

- Продюсеры: `acks=all`, `enable.idempotence=true`, батчи по 5–10 сообщений.
- Консьюмеры: коммит офсета **после** успешной записи в БД (at-least-once).
- Каждый консьюмер проверяет «уже обработано?» по уникальному ключу
  (например, `UNIQUE(cluster_id, publication_id)`), поэтому повторная доставка
  безопасна.
- Ретраи: 3 попытки с экспоненциальной паузой, затем в `pipeline.dlq` с
  исходным payload и текстом ошибки.
- Партиционирование по ключу даёт порядок для одного URL/кластера — без
  гонок при параллельных воркерах.

---

## 5. Как это видит интерфейс

Два канала, оба без прямого доступа к Kafka из браузера (брокер не должен
быть виден наружу):

### 5.1 HTTP для состояния
- `GET /api/signals?min_hotness=40&category=REGULATION` — лента карточек.
- `GET /api/signals/{id}` — карточка с `sources[]` и `hotness_breakdown`.
- `GET /api/digests/latest` — последний дайджест.
- `GET /api/stats` — воронка для визуализации «сколько шума отсеяно».

### 5.2 SSE для живого потока
`GET /api/events` отдаёт `text/event-stream`:

```
event: stage
data: {"stage":"embedded","count":12,"topic":"publications.embedded"}

event: signal
data: {"signal_id":"…","headline":"…","hotness":78.4,"category":"REGULATION"}

event: digest
data: {"digest_id":"…","item_count":5}
```

Мост SSE — консьюмер группы `ui-bridge`, читающий `publications.raw`,
`publications.embedded`, `publications.clustered`, `signals.created`,
`digest.ready` и вещающий в `asyncio.Queue` каждого подключённого клиента.

SSE выбран вместо WebSocket, потому что: одностороннее направление, работает
через обычный HTTP, реконнект встроен в браузер, не нужна инфраструктура
апгрейда соединения. WebSocket оставляем на случай действий пользователя из
чаята («пересобрать дайджест») — но такие действия удобнее делать
`POST /api/digests`, и событие придёт по тому же SSE.

**Подписка на конкретное окно:** клиент при подключении передаёт
`Last-Event-ID`; мост доигрывает пропущенные события из локального буфера
(последние 200 событий) или предлагает сделать `GET /api/signals` для полного
состояния. Так UI не «теряется» после перезагрузки страницы.

### 5.3 Telegram-бот
Тот же `signals.created` и `digest.ready` читает отдельная группа
`telegram-bot`: раз в день формирует сообщение из `digest.ready`, а критические
сигналы (`hotness >= 85` и `category == REGULATION`) отправляет сразу.
Бот не ходит в Kafka напрямую от имени пользователя — он получает только
проверенные сигналы из топика, что и есть разграничение доступа.

---

## 6. Развёртывание

```yaml
# infra/docker-compose.kafka.yaml — фрагмент
services:
  kafka:
    image: apache/kafka:3.9.0
    environment:
      KAFKA_NODE_ID: 1
      KAFKA_PROCESS_ROLES: broker,controller
      KAFKA_LISTENERS: PLAINTEXT://:9092,CONTROLLER://:9093
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://kafka:9092
      KAFKA_CONTROLLER_QUORUM_VOTERS: 1@kafka:9093
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
```

Внешний порт для локальной отладки — `29092`, только на `127.0.0.1`.
Kafka UI — `provectuslabs/kafka-ui` на `window.localhost`-порту `8088`.
Без SASL MVP не защищён — это осознанное ограничение, отмечено в
«ограничениях» презентации.

### Переменные окружения

```
APP_CONFIG__PIPELINE__MODE=inline        # inline | kafka
APP_CONFIG__PIPELINE__BOOTSTRAP=kafka:9092
APP_CONFIG__PIPELINE__GROUP_PREFIX=tw-dev
APP_CONFIG__PIPELINE__MAX_RETRIES=3
APP_CONFIG__LLM__TEMPERATURE=0.1
```

---

## 7. Режим `inline` — для защиты без брокера

`PipelineBus` с двумя реализациями с одинаковым интерфейсом
(`publish(topic, key, payload)` / `async def stream(topic)`):

- `KafkaBus` — боевой, `aiokafka`.
- `MemoryBus` — `asyncio.Queue` на топик, в процессе.

Весь остальной код (консьюмеры, SSE-мост, API) не знает, кто стоит за
интерфейсом. Это же делает возможным демо в одну команду:
`python -m backend.pipeline.run --mode inline --batch demo_batch.json`.

---

## 8. Минимальный чек-лист запуска

1. `docker compose -f infra/docker-compose.kafka.yaml up -d`
2. `bash infra/topics.sh` — топики и партиции.
3. `python -m backend.pipeline.run --mode kafka` — все воркеры.
4. `uvicorn backend.api.main:app --port 8005` — API и SSE.
5. Открыть UI, нажать «Прогнать батч», смотреть поток событий.
