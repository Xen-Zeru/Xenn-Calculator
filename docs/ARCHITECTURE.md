# Architecture

## Layering

Xenn Calculator uses clean architecture with feature-based vertical slices. Each
feature owns its `domain`, `data`, `application`, and `presentation` folders.

- `domain` — pure Dart entities and calculation logic. No Flutter imports.
- `data` — repositories, Drift table mappings, external service wrappers.
- `application` — Riverpod providers and use cases.
- `presentation` — screens and widgets. Contains no business logic.

Shared code lives in `core` (`database`, `theme`, `widgets`, and later `math`,
`network`, `utils`). Application composition lives in `app` (`router.dart`,
`app_shell.dart`, `app.dart`).

## State management

Riverpod providers are the single source of application state. Widgets read
state with `ref.watch` and dispatch actions through providers. The database is
exposed through `databaseProvider` and is disposed with the provider scope.

## Navigation

go_router defines a `StatefulShellRoute.indexedStack`, one branch per primary
destination. Branch state is preserved when switching tabs. Settings is a
top-level route. All paths are declared in `app/routes.dart`.

## Offline-first persistence

Drift (SQLite) is the only authoritative local store. The database is created
via `driftDatabase(name: 'xenn_calculator')`. A `UtcDateTimeConverter` stores
instants as epoch milliseconds so all timestamps are timezone independent.

Tables:

| Table | Purpose |
| --- | --- |
| `calculations` | Expressions, results, mode, favourite flag, error flag |
| `formulas` | Built-in and user formulas with metadata and verification flag |
| `settings` | Key/value user preferences |
| `search_cache` | Cached online search responses for offline reuse |
| `pending_sync` | Outbox for operations queued while offline |

Every feature that writes data does so through a repository in its `data`
layer. Presentation widgets never write to Drift directly.

## Math engines

Calculation engines are pure Dart in `domain` and must not import Flutter.
They return typed results or typed exceptions. No function may crash the app
on invalid input. Reference values are stored as test fixtures and compared
with tolerances, never with exact floating-point equality.

Phase 1 arithmetic uses `decimal` so `0.1 + 0.2` is exactly `0.3`. Division
returns a rational; terminating fractions are converted exactly, while
non-terminating ones are rounded to ten fractional digits before conversion.
The tokenizer accepts `+ - * / × ÷ − % ( )` and decimal numbers. Implicit
multiplication is intentionally rejected. `%` is a postfix divide-by-100
operator.

## Secret handling

Tavily credentials live only in the backend. The Flutter application stores at
most an opaque session token in `flutter_secure_storage`. No API key is ever
compiled into the client.
