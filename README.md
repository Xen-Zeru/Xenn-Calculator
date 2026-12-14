# Xenn Calculator

Offline-first statistical scientific calculator for Android, built with Flutter.

## Status

Phase 0 (foundation) is complete. Calculation features are not yet implemented;
each screen shows an explicit "Planned for Phase X" state. See
`docs/IMPLEMENTATION_PLAN.md` for the roadmap.

## Architecture

- Riverpod for state management
- go_router for navigation
- Drift (SQLite) for local-first persistence
- GetWidget for conventional UI components; custom widgets for the precision keypad
- Clean architecture: `domain` → `data` → `application` → `presentation`

See `docs/ARCHITECTURE.md` and `docs/DECISIONS.md`.

## Development

```bash
flutter pub get
dart run build_runner build
dart format .
flutter analyze
flutter test
```

Build verification:

```bash
flutter build apk --debug
flutter build linux --debug
```

## Security

Tavily credentials belong only in the backend. No API key is stored in this
application. Search results are cached as unverified references until reviewed.
