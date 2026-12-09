# Stack and tech rules

> **Status: Proposed, pending Project Tech Planner review.** The Project Tech Planner bot owns final tech decisions. Until it signs off, treat this as the default and raise anything that conflicts. Open items are in `open-tech-decisions.md`.

## Reuse from the Arvi Tradesman platform

| Area | Proposal | Same as Tradesman? |
| --- | --- | --- |
| Backend | Go, `chi` router, `pgx` + `sqlc`, `goose` migrations | Yes |
| Database | Postgres 16 + pgvector | Yes |
| Data access | `Store.Household(hid)` choke-point (Tradesman `Store.Tenant`) | Yes, renamed |
| Auth | **Logto, shared by all Arvi products (D-013).** Logto Cloud for beta (minimal data: name, phone or email); self-hosting stays an option via config. Adults only; kids have no login (D-009). Go verifies JWTs → `app_user` → member. Region and POPIA transfer check: T-17. Client work gets its own auth (D-014) | Yes, shared (T-01 decided, T-17 open) |
| AI orchestration | In Go: tool calling, confirm-before-execute, stateless model, DB as source of truth | Yes |
| Files | S3 (MinIO locally), Postgres stores keys only | Yes |
| Frontend | Flutter, one codebase: iOS, Android, web | Yes |
| State | Riverpod with code generation | Yes |
| Offline | Online-first; offline deferred | Yes |
| Hosting (QA and beta) | Shared Arvi AWS account (Arvi products only; client work like Bac-Care is hosted separately and handed over, D-014), af-south-1: EC2 t4g.small running docker compose with Caddy (HTTPS), RDS Postgres 16 with pgvector, ECR, SSM for secrets, SES, GitHub Actions with OIDC; tags `Project=arvi-home`, `Env=qa` | Same pattern as the AWS deployment plan |

## Architecture

```
Flutter app (Riverpod) ──HTTPS/SSE──> Go API ──> Postgres 16 + pgvector
                                         │──> S3 (shelf photos, temporary; slips in Drop 2)
                                         │──> AI provider (chat, vision, embeddings)
                                         └──> Push provider
Workers (same binary, job queue): plan generation, list builds, photo detection and matching, photo clean-up, reminders, re-validation (slip extraction in Drop 2)
```

Layering in Go: `routes → service → repository → database`. Routes validate input and declare permissions. Services hold business rules and own transactions. Repositories hold SQL only. AI tools call services, never repositories.

## Flutter rules (Jeandre's standing rules)

- **No `setState`** anywhere. CI fails on it.
- **Riverpod** for all state (code generation, `riverpod_annotation`).
- **Business logic is always separate from screens.** `data/` (API clients, DTOs), `domain/` (plain Dart logic, exposed through providers), `presentation/` (screens are `ConsumerWidget`s that watch and render only). No `FutureBuilder` or `StreamBuilder` for app data.
- `go_router` for navigation; sidebar or drawer; **no bottom navigation bar**.
- Every colour, font and radius from `BrandTokens` via `buildAppTheme` (derived from the concept PNGs). No screen names a colour.
- Fonts bundled; no runtime font fetching.
- 48 px minimum touch targets.

## Go rules

- `context.Context` first on every service and repository method.
- Errors wrapped with `fmt.Errorf("...: %w", err)`, never swallowed.
- Money in integer cents; quantities as decimals with a unit; conversions in `internal/units`.
- UTC in the database; `Africa/Johannesburg` for display and scheduling.
- Integration tests with `testcontainers-go` against real Postgres.
- Safety-critical packages (`internal/rules`, permissions) have no dependency on the AI package.
