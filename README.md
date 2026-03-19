# MTG Commander Deck Builder — RAG Chatbot

A production-quality AI application that builds Magic: The Gathering Commander decks through natural language conversation. You describe a commander and a playstyle; the system retrieves semantically relevant cards from a local vector store, passes them as grounded context to Claude, and returns a validated, explained 99-card deck.

**Live demo:** https://tribal-radar-490716-k5-6707e.web.app
**API:** https://deckbuilder-api-cg7zrdefla-uc.a.run.app

This project is a portfolio demonstration of **LLM orchestration patterns in a real Rails API** — not a toy chat wrapper, but a system that handles retrieval, prompt chaining, token budgeting, async pipelines, resilience, and observability. Every decision maps directly to patterns used in production AI products.

---

## What It Does

1. **You chat** — describe what kind of Commander deck you want in plain English.
2. **Intent is parsed** — Claude extracts commander name, color identity, bracket, and play style from your message.
3. **Cards are retrieved (RAG)** — a local `pgvector` index of Scryfall's bulk card data is queried using cosine-similarity search against sentence embeddings (`all-MiniLM-L6-v2` via the `informers` gem). Candidates are filtered for Commander legality and color identity before being handed to the LLM.
4. **Deck is built** — Claude selects 99 cards from the retrieved pool by numbered ID (never inventing cards that weren't provided), categorizes them by role, and returns structured JSON.
5. **Deck is validated** — a rules engine checks card counts, Commander legality, singleton violations, color identity compliance, and bracket estimation — independent of the LLM.
6. **Deck is explained** — Claude writes a strategy summary, key synergies, and a mulligan guide grounded in the actual cards chosen.
7. **Everything is metered** — every request logs tokens in/out, latency, cost estimate, and RAG relevance scores to a `metric_events` table.

---

## Architecture

```
React + Vite (TypeScript)
        │
        ▼
Rails 8.0 API (JSON)
        │
   ┌────┴────────────────────────────────┐
   │           Prompt Chain              │
   │  Step 1: IntentAnalyzer             │  ← Claude: NL → structured JSON intent
   │  Step 2: CardRetriever              │  ← pgvector cosine similarity (no LLM)
   │  Step 3: DeckBuilder                │  ← Claude: select 99 cards from RAG pool
   │  Step 4: DeckValidator              │  ← rules engine: legality + bracket check
   │  Step 5: DeckExplainer              │  ← Claude: strategy narrative
   └─────────────────────────────────────┘
        │
   ┌────┴────────────────────────────────┐
   │          Async / Background         │
   │  IngestBulkCardsJob                 │  ← downloads Scryfall bulk JSON (~300 MB)
   │  ProcessCardBatchJob                │  ← transforms + persists card records
   │  EmbedCardBatchJob                  │  ← generates and stores embeddings
   │  GenerateDeckJob                    │  ← async deck generation pipeline
   │  MetricsFlushJob                    │  ← periodic metrics aggregation
   └─────────────────────────────────────┘
        │
   PostgreSQL 16 + pgvector              ← IVFFlat index, cosine distance
   Solid Queue (via PostgreSQL)          ← job queue + recurring tasks, no Redis
```

---

## Production AI Patterns — In Detail

This section explains why each system design decision exists and how it maps to the challenges that appear in real AI products.

### 1. RAG (Retrieval-Augmented Generation)

**What it is:** Before calling Claude to build a deck, the `CardRetriever` encodes the user's intent into a vector embedding using a local sentence transformer model (`all-MiniLM-L6-v2`). It then runs a cosine similarity search against ~27,000 pre-embedded Magic cards stored in PostgreSQL via `pgvector`. The top 150 most semantically relevant cards are returned and injected directly into the LLM prompt as numbered list items.

**Why it matters in production:** Without RAG, Claude would hallucinate card names or suggest cards that don't exist or aren't legal in the format. The LLM's training data is static and months or years old; your product's domain data is dynamic and authoritative. RAG closes that gap by grounding generation in a live, controlled knowledge base. The same pattern applies to any AI product that answers questions about internal documents, product catalogs, support tickets, or code repositories.

**How the hallucination guard works end to end:**
- The retriever pre-filters the candidate pool for color identity and Commander legality before the LLM ever sees the cards
- The prompt instructs Claude to select cards *only* by their `[ID]` number from the injected list
- The parser validates every returned ID against the known candidate set — IDs that weren't in the list are counted as hallucinations and discarded
- The validator independently re-checks color identity and singleton rules on the final selection
- Hallucination events are recorded in `metric_events` so the rate can be tracked over time

**Retrieval scale:** Embedding 27,000 cards locally (no API call) takes ~2 minutes on first run and is done once. Query time for a single cosine search is under 10ms with the IVFFlat index.

---

### 2. Structured Prompt Chaining

**What it is:** The pipeline is split into five discrete services (`IntentAnalyzer`, `CardRetriever`, `DeckBuilder`, `DeckValidator`, `DeckExplainer`) orchestrated by `Ai::PromptChain`. Each service has a single responsibility and a typed output contract (`Data.define` structs).

**Why it matters in production:** Monolithic "do everything in one prompt" approaches hit hard limits quickly — context windows overflow, errors are opaque, evaluation is impossible, and latency is all-or-nothing. Breaking the chain into steps means:
- Each step can be tested, evaluated, or swapped independently
- Errors are localized — a JSON parse failure in `IntentAnalyzer` doesn't break deck generation
- Latency can be attributed to specific steps via logging
- Steps can be parallelized or cached as the product scales
- Prompts and retrieval logic evolve separately from the validation logic

The `PromptChain` records timing and token consumption across all steps into a single `MetricEvent`, giving a per-request cost and latency view without polluting individual services with observability concerns.

---

### 3. Externalized Prompt Context Files

**What it is:** System-level instructions are stored in version-controlled Markdown files under `config/prompts/` and loaded at runtime via `Ai::PromptContext`. Three files are maintained:

- `commander_rules.md` — canonical Commander format rules injected into `DeckBuilder` and `DeckExplainer` (100-card rule, singleton, color identity, bracket definitions, recommended composition ratios)
- `hallucination_guard.md` — strict anti-hallucination instructions injected into `DeckBuilder` (only select by ID, JSON-only output, no invented cards)
- `query_optimization.md` — scope and focus rules injected into `IntentAnalyzer` and `DeckExplainer` (domain restriction, intent extraction discipline, explanation focus)

Files are read once and cached in memory after first load.

**Why it matters in production:** Inline prompt strings buried in Ruby heredocs are a maintenance liability. They are invisible to non-engineers, untestable in isolation, and easy to accidentally corrupt during refactors. In production AI systems, prompt content is treated as a first-class configuration artifact — it has its own review history, can be updated by domain experts without touching application code, and can be diffed and audited independently from business logic. Externalizing prompts also makes it possible to A/B test prompt variants or load environment-specific instructions without code changes.

The two failure modes these files specifically address:
- **Hallucination:** Claude selecting cards not in the injected list, or violating color identity rules — guarded by `hallucination_guard.md`
- **Scope drift:** Claude responding conversationally instead of returning JSON, or answering off-topic questions — guarded by `query_optimization.md`

---

### 4. Token Budget Management

**What it is:** `TokenBudgetManager` is instantiated per request and tracks input and output token counts across every LLM call in the chain. Each step has a pre-configured `max_tokens` ceiling (`intent_analyzer: 1024`, `deck_builder: 8192`, `deck_explainer: 4096`). A total chain budget (default 30,000 tokens, overridable via `TOKEN_BUDGET_PER_CHAIN` env var) prevents runaway costs. Actual token usage is persisted to `metric_events` at chain completion, including a calculated cost estimate based on Claude Sonnet 4.6 pricing.

**Why it matters in production:** LLM costs are unbounded by default — a single misbehaving prompt or an edge-case input can consume orders of magnitude more tokens than expected. Production AI products need per-request cost attribution to:
- Identify which steps are expensive and optimize them
- Alert when usage spikes unexpectedly
- Attribute costs to features, users, or sessions
- Set hard ceilings before a bug becomes a billing incident

The step-level `max_tokens` caps also serve a secondary purpose: they enforce that each step returns appropriately scoped output. `IntentAnalyzer` has no business returning 4,000 tokens — constraining it to 1,024 catches prompt failures early.

---

### 5. Deterministic Validation Layer

**What it is:** `DeckValidator` runs after `DeckBuilder` and checks the LLM's output against hard rules entirely in Ruby — no LLM involved. It enforces:
- Exactly 100 cards total
- No commander missing
- Singleton rule (no duplicates except basic lands) via `Mtg::SingletonValidator`
- Color identity compliance via `Mtg::ColorIdentityValidator`
- Bracket estimation via `Mtg::CommanderBracketScorer`
- Hallucination count reported from `DeckBuilder`

Validation errors block the response; warnings are passed downstream to the explainer to surface to the user.

**Why it matters in production:** LLMs are probabilistic. Even well-prompted models produce invalid output some percentage of the time. Treating LLM output as untrusted data — and validating it the same way you would validate any external API response — is a foundational production AI pattern. The validator is the "never trust, always verify" layer. It also means that when the model produces bad output, it is detected immediately and the error is specific (`"Color identity violations: Lightning Bolt"`) rather than opaque.

---

### 6. Async Data Ingestion Pipeline

**What it is:** Loading Scryfall's ~300 MB bulk card JSON, transforming and persisting ~27,000 card records, and generating sentence embeddings for each card is a multi-stage Solid Queue pipeline: `IngestBulkCardsJob` → `ProcessCardBatchJob` → `EmbedCardBatchJob`. Batches are processed in parallel; the pipeline is resumable (already-embedded cards are skipped). A `MetricsFlushJob` runs on a recurring schedule (via `config/recurring.yml`) to aggregate raw metric events. All job state lives in PostgreSQL — no Redis required.

**Why it matters in production:** Any AI product that depends on a vector index needs a strategy for keeping that index fresh. Whether it's syncing product catalog updates, re-embedding documents after a model change, or ingesting new support articles — the ingestion pipeline is a first-class production concern. Key requirements are the same here as they are in real products: async (don't block web requests), resumable (don't re-embed 27,000 cards on failure), observable (know how far along ingestion is), and scalable (process in parallel batches).

---

### 7. Resilience Patterns

**Circuit breakers** (`Circuitbox`) wrap all Anthropic API calls. When the upstream LLM is degraded or rate-limited, the circuit opens after a threshold of failures and fast-fails subsequent requests rather than queuing up timeouts. This is critical for AI products where upstream latency is high and variable — a slow LLM without a circuit breaker can exhaust the web server's thread pool.

**Retry with backoff** (`faraday-retry`) handles transient network errors and 429 rate-limit responses from the Anthropic API with exponential backoff, keeping the user experience stable during brief upstream issues.

**Rate limiting** (`Rack::Attack`) protects the Rails API from abuse at the HTTP layer without requiring application-level logic.

**Idempotency keys** on `GenerationRequest` mean that if a client retries a failed deck generation (e.g. on network timeout), the server detects the duplicate and returns the already-generated result rather than billing for a second full chain execution.

---

### 8. Observability

Every LLM call and RAG retrieval writes a `MetricEvent` record with:
- `event_type` — `chat_request`, `rag_retrieval`, `hallucination_detected`
- `duration_ms` — latency for that step
- `tokens_input` / `tokens_output` — per-request token usage
- `cost_usd` — estimated cost at chain completion
- `rag_score` — cosine distance of the top retrieved card (retrieval quality signal)
- `metadata` — flexible JSONB for step-specific context (commander name, bracket, hallucination count)

**Why it matters in production:** You cannot improve what you cannot measure. Observability for AI features means tracking not just uptime and latency but also quality metrics — hallucination rate, retrieval relevance, validation pass rate, and cost per request. These metrics answer the questions that matter for an AI product: Is the model degrading? Are prompts getting more expensive after a change? Which users or use cases are driving cost?

---

## Stack

| Layer | Technology |
|---|---|
| API | Ruby 3.3.0, Rails 8.0 (API mode) |
| Frontend | React 18, TypeScript, Vite, Tailwind CSS |
| Database | PostgreSQL 16 + pgvector extension |
| Vector search | `neighbor` gem (pgvector), IVFFlat index, cosine similarity |
| Embeddings | `informers` gem — `all-MiniLM-L6-v2` (local, no API call) |
| LLM | Claude Sonnet 4.6 via Faraday (Anthropic Messages API) |
| Background jobs | Solid Queue 1.3 (PostgreSQL-backed, no Redis) |
| Resilience | `circuitbox` (circuit breakers), `faraday-retry`, `rack-attack` |
| Serializers | Blueprinter |
| API docs | rswag (OpenAPI / Swagger) |
| Testing | RSpec, FactoryBot, VCR, WebMock, Shoulda Matchers |
| Dev tooling | Brakeman, RuboCop Rails Omakase |
| Card data | [Scryfall Bulk Data API](https://scryfall.com/docs/api/bulk-data) |

---

## Key Design Decisions

| Pattern | Implementation | Why |
|---|---|---|
| RAG grounding | pgvector cosine search, injected numbered list into prompt | Eliminates hallucinated card names; bounds the LLM's answer space to real, legal cards from a controlled set |
| Hallucination guard | ID-based selection + post-parse ID validation + rules-engine re-check | Defense in depth — three independent layers catch invalid LLM output before it reaches the user |
| Prompt chaining | `Ai::PromptChain` — 5 sequential steps, each a typed service | Separation of concerns; each step is testable, swappable, and observable independently |
| Externalized prompts | `config/prompts/*.md` loaded via `Ai::PromptContext` | Prompt content is a versioned, auditable artifact separate from application code |
| Token budgeting | `TokenBudgetManager` tracks input/output tokens across the full chain | Prevents runaway costs; enables per-request cost attribution and step-level ceiling enforcement |
| Deterministic validation | `DeckValidator` enforces rules in Ruby, not via LLM | LLM output is treated as untrusted; hard rules are enforced deterministically and produce specific error messages |
| Idempotency | `GenerationRequest` keyed on a client-supplied idempotency key | Safe to retry on network failure without triggering duplicate LLM calls or billing |
| Circuit breakers | `Circuitbox` wrapping Anthropic API calls | Fails fast when the upstream LLM is degraded instead of exhausting the thread pool with queued timeouts |
| Rate limiting | `Rack::Attack` | Protects the API from abuse without application-level logic |
| Observability | `MetricEvent` — latency, tokens, cost, RAG score, hallucination count per request | Real cost and quality tracking; enables regression detection after prompt or model changes |
| Background ingestion | Multi-stage Solid Queue pipeline for Scryfall bulk data | 300 MB / 27k cards must be processed async, in batches, and resumably — all job state in PostgreSQL, no Redis |

---

## Local Development

### Prerequisites

- Ruby 3.3.0 (via rbenv or asdf)
- Node.js 20+
- Docker (for Postgres) **or** a local install of PostgreSQL 16 with pgvector

> **pgvector note:** If running Postgres locally without Docker, pgvector must be compiled from source for PostgreSQL 16 (Homebrew only ships pgvector for PG17/18 as of early 2026).

> **No Redis required** — background jobs run via Solid Queue, which uses PostgreSQL as its queue store.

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

# 8. Start Solid Queue worker (separate terminal)
bin/jobs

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

This runs as a multi-stage Solid Queue pipeline. Monitor job progress by querying `SolidQueue::Job` directly in the Rails console, or check the Rails logs.

---

## Running Tests

```bash
bundle exec rspec
```

All tests use VCR cassettes or WebMock stubs — no live API calls, no network required.

---

## What This Demonstrates for a Portfolio

This project is built to show how LLM-powered features are engineered at a production level, not just how to call an API:

- **RAG pipeline end to end** — data ingestion, embedding generation, vector indexing, semantic retrieval, prompt injection, and grounded generation in a single coherent system
- **Multi-layer hallucination control** — retrieval pre-filtering, prompt-level ID constraints, parse-time ID validation, and deterministic rules-engine re-verification operating independently
- **Externalized, versioned prompt management** — treating prompt content as a configuration artifact with its own review history, separate from application code
- **Token cost attribution** — per-request cost tracking at the step level, with configurable ceilings and persistent audit records
- **Prompt chaining with typed contracts** — a structured multi-step pipeline where each step has a defined input, output, and failure mode
- **Async AI workloads** — bulk embedding pipelines that are resumable, retryable, and batchable at scale
- **Production resilience for LLM APIs** — circuit breakers, retry with backoff, rate limiting, and idempotency applied specifically to the failure modes of probabilistic upstream services
- **Full-stack integration** — a typed TypeScript/React frontend consuming a well-documented, OpenAPI-specified Rails JSON API

---

## License

MIT
