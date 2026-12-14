# Architecture Decision Records

## ADR-001 — Clean architecture with feature slices

Accepted. Mirrors the established convention in the sibling Xenn Do project.
Keeps math logic testable without Flutter and prevents UI code from owning
business rules.

## ADR-002 — Riverpod and go_router

Accepted. Both are already used in Xenn Do, so the team has an existing
maintenance pattern. Riverpod providers own state; go_router owns navigation.

## ADR-003 — Drift for offline storage

Accepted. Drift provides typed queries, schema migrations, and in-memory
databases for tests. All user data is local-first.

## ADR-004 — GetWidget scope

GetWidget is included as designated by the project instructions. It is used
for conventional screens and components. The calculator keypad remains a
custom widget because dense mathematical layouts, long-press secondary
functions, and precision display are not provided by a generic component
library.

## ADR-005 — Backend-only Tavily credentials

Accepted. The Flutter client calls a protected backend which holds the Tavily
key. Search snippets are stored as unverified cached references and are never
promoted into the built-in formula database without mathematical review.

## ADR-006 — Released platform targets

Android and Linux are targeted first because the environment has working
toolchains for both. iOS needs macOS and web needs Chrome; both are deferred.
