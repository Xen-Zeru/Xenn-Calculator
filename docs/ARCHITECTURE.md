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
| `calculations` | Expressions, results, mode, angle unit (v2), favourite flag, error flag |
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

Arithmetic uses `decimal` so `0.1 + 0.2` is exactly `0.3`.

### Expression grammar

Precedence, lowest to highest:

1. `+` `-`
2. `*` `/` and implied multiplication, left to right
3. unary `+` `-`, then postfix `%` (divide by 100)
4. `^`, right-associative (`2^3^2 = 512`); the exponent may be signed
5. primaries: numbers, constants, `name(args)`, `( … )`, then postfix `!`

- **Implied multiplication.** An operand followed directly by a function,
  constant or `(` multiplies: `2π`, `3sin(30)`, `(1+2)(3)`. It has the same
  precedence as `×`, so `6/2(3) = 9`. Two adjacent numbers (`2 3`) are a
  syntax error. There is no E-notation input: `2e` means `2 × e`.
- **Functions.** `sin cos tan asin acos atan` (angle unit applies),
  `sinh cosh tanh`, `ln`, `log10`, `log(x)` (base 10), `log(b, x)`
  (**base first**), `exp`, `sqrt`/`√`, `cbrt`, `root(n, x)`, `pow(x, y)`,
  `abs floor ceil round`, `fact`/`!`. Constants: `pi`/`π`, `e`, `tau`/`τ`,
  `phi`/`φ`.
- **Conventions.** `0^0 = 1` (IEEE-754, Dart, Python, NumPy). Domain errors
  such as `sqrt(-1)`, `ln(0)`, `asin(2)`, `tan(90°)`, or a negative base with
  a fractional exponent produce a typed `InvalidDomainException`.

### Precision model

- The user picks 6, 8, 10, 12 or 15 decimal places (default 10).
- The engine works with that many digits plus 5 guard digits, then rounds the
  final result **once**. Constants such as π keep 50 digits until that point.
- Exact operations (`+ - ×`, terminating `/`, integer powers, factorial) stay
  in `Decimal`. Transcendental functions use IEEE-754 doubles and are
  converted with 15 significant digits, so they are accurate to about
  15 significant digits. At 15 decimal places, double rounding can show in
  the last digit.
- Trigonometric inputs in degrees are reduced modulo 360 exactly before
  conversion. sin and cos results below 1e-15 are treated as zero, so
  `sin(180°) = 0` and `tan(90°)` is reported as undefined.
- Integer powers estimate the result size first. More than 10,000 digits is
  a `NumericOverflowException`; results too small to show return 0. This
  stops inputs like `9^9^9` from freezing the app.
- Display uses plain notation, switching to scientific notation (14
  significant digits, for example `4.0238726007709e+2567`) for magnitudes of
  at least 1e15 or below the chosen precision.

### Settings

Angle unit and precision live in the `settings` key/value table through
`SettingsRepository`. Invalid stored values fall back to the defaults.
`calculatorEngineProvider` rebuilds the engine when they change.

## Secret handling

Tavily credentials live only in the backend. The Flutter application stores at
most an opaque session token in `flutter_secure_storage`. No API key is ever
compiled into the client.
