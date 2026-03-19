# MTG Commander Deck Builder — RAG Chatbot

A production-quality AI application that builds Magic: The Gathering Commander decks through natural language conversation. You describe a commander and a playstyle; the system retrieves semantically relevant cards from a local vector store, passes them as grounded context to Claude, and returns a validated, explained 99-card deck.

This project is a portfolio demonstration of **LLM orchestration patterns in a real Rails API** — not a toy chat wrapper, but a system that handles retrieval, prompt chaining, token budgeting, async pipelines, resilience, and observability.

---

## What It Does

1. **You chat** — describe what kind of Commander deck you want in plain English.
2. **Intent is parsed** — Claude extracts commander name, color identity, bracket, and play style from your message.
3. **Cards are retrieved (RAG)** — a local `pgvector` index of Scryfall's bulk card data is queried using cosine-similarity search against sentence embeddings (`all-MiniLM-L6-v2` via the `informers` gem). The top candidates are filtered for Commander legality and color identity.
4. **Deck is built** — Claude selects 99 cards from the retrieved pool (never hallucinating cards that weren't provided), categorizes them, and writes a mulligan guide.
5. **Deck is validated** — a rules engine checks card counts, Commander legality, color identity violations, and bracket compliance.
6. **Deck is explained** — Claude writes a strategy summary grounded in the actual cards chosen.
7. **Everything is metered** — every request logs tokens in/out, latency, cost, and RAG relevance scores to a `metric_events` table.

---

## Architecture

```
React + Vite (TypeScript)
        │
        ▼
Rails 7.2 API (JSON)
        │
   ┌────┴────────────────────────┐
   │         Prompt Chain        │
   │  IntentAnalyzer             │  ← Claude: parse natural language
   │  CardRetriever              │  ← pgvector cosine similarity search
   │  DeckBuilder                │  ← Claude: select cards from RAG pool
   │  DeckValidator              │  ← rules engine: legality + bracket
   │  DeckExplainer              │  ← Claude: strategy summary
   └─────────────────────────────┘
        │
   ┌────┴────────────────────────┐
   │        Async / Background   │
   │  IngestBulkCardsJob         │  ← downloads Scryfall bulk data
   │  ProcessCardBatchJob        │  ← transforms + persists cards
   │  EmbedCardBatchJob          │  ← generates embeddings in batches
   │  GenerateDeckJob            │  ← async deck generation
   │  MetricsFlushJob            │  ← periodic metrics aggregation
   └─────────────────────────────┘
        │
   PostgreSQL 16 + pgvector      ← vector index (IVFFlat, cosine)
   Redis + Sidekiq               ← job queue + cron
```

### Key Design Decisions

| Pattern | Implementation | Why |
|---|---|---|
| RAG grounding | pgvector cosine search, injected into Claude prompt | Eliminates hallucinated card names; bounds the LLM's answer space to real, legal cards |
| Prompt chaining | `Ai::PromptChain` — 5 sequential steps, each with its own service | Separation of concerns; each step can be tested, swapped, or retried independently |
| Token budgeting | `TokenBudgetManager` tracks input/output across the full chain | Prevents runaway costs; enables per-request cost logging |
| Idempotency | `GenerationRequest` keyed on a client-supplied idempotency key | Safe to retry; avoids duplicate deck generation on network failure |
| Circuit breakers | `Circuitbox` wrapping Anthropic API calls | Fails fast when the upstream LLM is degraded instead of queuing up timeouts |
| Rate limiting | `Rack::Attack` | Protects the API from abuse without middleware complexity |
| Observability | `MetricEvent` model: latency, tokens, cost, RAG score, per request | Real cost and quality tracking, not just logs |
| Background ingestion | Multi-stage Sidekiq pipeline for Scryfall bulk data | Scryfall's bulk JSON is ~300 MB; embedding ~27k cards must be async and resumable |

---

## Stack

| Layer | Technology |
|---|---|
| API | Ruby 3.3.0, Rails 7.2 (API mode) |
| Frontend | React 18, TypeScript, Vite, Tailwind CSS |
| Database | PostgreSQL 16 + pgvector extension |
| Vector search | `neighbor` gem (pgvector), IVFFlat index, cosine similarity |
| Embeddings | `informers` gem — `all-MiniLM-L6-v2` (local, no API call) |
| LLM | Claude claude-sonnet-4-6 via Faraday (Anthropic Messages API) |
| Background jobs | Sidekiq 7, sidekiq-cron, Redis 7 |
| Resilience | `circuitbox` (circuit breakers), `faraday-retry`, `rack-attack` |
| Serializers | Blueprinter |
| API docs | rswag (OpenAPI / Swagger) |
| Testing | RSpec, FactoryBot, VCR, WebMock, Shoulda Matchers |
| Dev tooling | Brakeman, RuboCop Rails Omakase |
| Card data | [Scryfall Bulk Data API](https://scryfall.com/docs/api/bulk-data) |

---

## Local Development

### Prerequisites

- Ruby 3.3.0 (via rbenv or asdf)
- Node.js 20+
- Docker (for Postgres + Redis) **or** local installs of PostgreSQL 16 with pgvector and Redis 7

> **pgvector note:** If running Postgres locally without Docker, pgvector must be compiled from source for PostgreSQL 16 (Homebrew only ships pgvector for PG17/18 as of early 2026).

### Setup

```bash
# 1. Clone
git clone <repo-url>
cd deckbuilder-rag

# 2. Install Ruby dependencies
bundle install

# 3. Install frontend dependencies
cd client && npm install && cd ..

# 4. Start backing services
docker-compose up -d

# 5. Set environment variables
cp .env.example .env
# Add your Anthropic API key: ANTHROPIC_API_KEY=sk-ant-...

# 6. Create and migrate the database
bin/rails db:create db:migrate

# 7. Start the Rails API
bin/rails server

# 8. Start Sidekiq (separate terminal)
bundle exec sidekiq

# 9. Start the frontend (separate terminal)
cd client && npm run dev
```

The API runs on `http://localhost:3000`. The frontend runs on `http://localhost:5173`. Swagger UI is at `http://localhost:3000/api-docs`.

### Ingest Card Data

The RAG index needs Scryfall card data loaded and embedded before the chatbot can retrieve cards:

```bash
# Enqueue the full ingestion pipeline (downloads, transforms, embeds ~27k cards)
bin/rails runner "IngestBulkCardsJob.perform_later"
```

This runs as a multi-stage Sidekiq pipeline. Monitor progress via Sidekiq Web UI at `http://localhost:3000/sidekiq`.

---

## Running Tests

```bash
bundle exec rspec
```

All tests use VCR cassettes or WebMock stubs — no live API calls, no network required.

---

## What This Demonstrates for a Portfolio

This project is built to show how LLM-powered features are engineered at a production level, beyond prompt engineering:

- **RAG pipeline end to end** — data ingestion, embedding, vector indexing, retrieval, prompt injection, and grounded generation
- **Prompt chaining with observable steps** — not a single monolithic prompt but a structured sequence where each step has a clear contract
- **Async AI workloads** — long-running jobs (bulk embedding) that are resumable, retryable, and observable
- **Cost and quality observability** — every LLM call is metered; RAG relevance scores are stored alongside token costs
- **Production resilience patterns** — circuit breakers, retry with backoff, rate limiting, and idempotency keys applied to AI-specific failure modes
- **Full-stack integration** — a typed TypeScript/React frontend consuming a well-documented Rails JSON API

---

## License

MIT
