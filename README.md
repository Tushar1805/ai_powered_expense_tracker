# Expense Tracker — AI Receipt Scanning & Spending Insights

Flutter technical assignment submission. **MVVM architecture**, **BLoC** for state
management, **SQLite (`sqflite`)** for local storage, and a provider-agnostic
AI layer (OpenAI or Gemini) powering Feature 1 (receipt scanning) and
Feature 2 (spending insights).

## Setup

1. Copy `.env.example` to `.env` and add **one** AI provider's key:
   ```bash
   cp .env.example .env
   # edit .env: set AI_PROVIDER=openai (or gemini) and the matching key
   ```
2. Run:
   ```bash
   flutter run
   ```

If no `.env`/API key is present, the app still runs fully — manual expense
CRUD works normally, and the AI screens show a clear "AI not configured"
state instead of crashing (see `AiConfig.isConfigured`).

## Architecture — MVVM

```
lib/
  domain/           # Model layer: entities, repository contracts, use cases
                     # (framework-agnostic, no Flutter/SQLite/HTTP imports)
  data/             # Model implementation: SQLite datasource, AI HTTP
                     # datasource, repository implementations, DB models
  presentation/
    bloc/           # ViewModel layer: one BLoC per feature area
    screens/        # View layer: Flutter widgets, dumb w.r.t. business logic
    widgets/        # Shared, stateless presentational widgets
  core/             # DI (get_it), theme, DB bootstrap, Result type, config
```

- **View** (screens/widgets) only reads BLoC `state` and dispatches `event`s —
  it never talks to a repository or the database directly.
- **ViewModel** (BLoC) holds all UI state and orchestrates repositories/use
  cases. `ExpenseBloc`, `ReceiptScanBloc`, and `InsightsBloc` are each scoped
  to one feature so they stay small and independently testable.
- **Model** (domain + data) is the only place that knows about SQL or HTTP.
  Swapping SQLite for Hive/Isar, or OpenAI for Gemini, is a change confined
  to `data/`, requiring zero changes to any BLoC or screen.

### Why a small use-case layer, but no repository per screen
CRUD (`ExpenseRepository`) is simple enough that the BLoC calls it directly —
adding a `AddExpenseUseCase` that just forwards one call would be pure
boilerplate. The two AI features, however, have real logic worth isolating:
`ScanReceiptUseCase` enforces "always require review before save" and
category normalization; `GenerateInsightsUseCase` computes all numeric
stats locally (so figures are exact and reproducible) and only delegates
prose generation to the AI, with a graceful local-fallback narrative if the
AI call fails. Both are unit-testable without touching Flutter or SQLite.

## Feature 1 — AI Receipt Scanner

- Capture (camera) or pick (gallery) a receipt image via `image_picker`.
- Image bytes go to `AiRemoteDataSource`, which builds the right request for
  whichever provider is configured (`AI_PROVIDER=openai|gemini`) — both use
  a vision-capable model and are prompted to return **only JSON**.
- Response parsing (`_parseJsonContent`) strips ```json fences and stray
  prose defensively, since real models don't always follow "JSON only"
  perfectly.
- **Invalid/incomplete responses are handled gracefully**: a fully
  unreadable receipt yields `ReceiptScanResult.unreadable()` → the review
  form opens blank for manual entry instead of showing an error dead-end.
  A partially-read receipt (e.g. amount found, date missing) still opens
  the review form with whatever fields *were* extracted pre-filled.
- The extracted data is **never auto-saved** — it always routes through
  `AddEditExpenseScreen` for review/edit, satisfying the brief's explicit
  requirement.

## Feature 2 — AI Spending Insights

- Generated **on demand** via a button on the Insights tab (not automatic).
- Deterministic stats (total, category breakdown, largest expenses) are
  computed in Dart, not by the AI, so displayed numbers are always exact.
- The AI is prompted only to turn those already-computed numbers into a
  short natural-language report with a trend note and one actionable
  recommendation — avoiding AI-hallucinated figures.
- If the AI call fails (missing key, offline, rate limit), the use case
  still returns a locally-generated factual narrative rather than blocking
  the whole feature — see `GenerateInsightsUseCase._fallbackNarrative`.
- A pie chart (`fl_chart`) visualizes the category breakdown alongside the
  narrative and a largest-expenses list.

## Local storage

`sqflite`, one `expenses` table, indexed on `date` and `category`. All SQL
lives in `ExpenseLocalDataSource` — nothing above it ever sees a `Map` or a
raw query.

## State management

`flutter_bloc`, one BLoC per feature (`ExpenseBloc`, `ReceiptScanBloc`,
`InsightsBloc`), each provided scoped to the screen that needs it via
`BlocProvider` + `get_it` factories, so navigating away disposes it cleanly.

## Known trade-offs / what I'd add with more time

- No pagination — fine for a personal expense list at this scale, would add
  it for a large multi-year dataset.
- No image compression beyond `image_picker`'s `imageQuality`/`maxWidth` —
  would add server-side resizing if this became a real backend-backed app.
- Insights are computed over the full history on every "Generate" tap;
  for a production app I'd let the user pick a date range.
- Unit tests: `bloc_test`/`mocktail` are in `pubspec.yaml` ready to use;
  given the assignment's time box I prioritized breadth (both AI features
  fully working end-to-end) over writing the test suite — happy to walk
  through how I'd test each layer in the Round 2 discussion.
