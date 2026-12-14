# Implementation Plan

Abridged roadmap. Full acceptance criteria are tracked in `AGENTS.md` and the
technical specification produced before implementation began.

| Phase | Scope | Exit criteria |
| --- | --- | --- |
| 0 — Foundation | Flutter scaffold, folder structure, Riverpod, go_router, Drift schema, design tokens, CI | `flutter analyze` clean, `flutter test` green, app launches on Linux and Android |
| 1 — Core calculator | Expression parser, arithmetic keypad, display, local history, error states | Reference arithmetic suite passes; history survives restart; division by zero produces a typed error |
| 2 — Scientific engine | Trigonometry, logarithms, powers, roots, constants, angle units, precision control | Every function matches independent reference values within tolerance |
| 3 — Statistics and formulas | Univariate/bivariate statistics, formula JSON assets, formula browser, solver | Results match NumPy; all formula metadata fields render offline |
| 4 — Discovery | FastAPI Tavily proxy, authentication, client search, cache, outbox | API key absent from client bundle; cached results work offline |
| 5 — Polish | Themes, accessibility, golden tests, backup/import, signed release | Full suite green and release artifacts produced |

## Phase 0 status

Completed: scaffold, dependencies, database schema, theme tokens, shared state
widgets, navigation shell, CI, architecture documentation.

Not completed: all calculation features. Screens currently display explicit
"Planned for Phase X" states so unfinished work is not presented as complete.

## Phase 1 status

Completed: pure-Dart tokenizer, recursive-descent parser and engine using exact
`Decimal` arithmetic; typed calculation exceptions; responsive calculator
display and keypad; Riverpod controller; Drift-backed calculation repository;
working History screen with favourite and delete actions.

Verified: 18 engine reference/edge tests, 4 repository tests, 5 calculator UI
tests, navigation and design-system tests. `flutter analyze` clean.

Known limitations: implicit multiplication is rejected rather than guessed;
postfix `%` means divide by one hundred; scientific functions and power
operators are deferred to Phase 2; non-terminating division is rounded to ten
fractional digits.

## Next phase

Phase 2 extends the expression grammar with scientific functions, constants,
angle units and configurable precision, each backed by independent reference
values.
