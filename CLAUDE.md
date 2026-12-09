# CLAUDE.md: Arvi Home

Context for AI coding assistants in this repository. Read it fully before writing code. If a task conflicts with anything here, stop and ask Jeandre.

## What this is

Arvi Home is a chat-first, voice-first family home assistant. A household plans its monthly meals around everyone's food rules, keeps a pantry that tracks itself, gets shopping lists built from the plan minus what is in stock, and keeps the pantry up to date from photos of the shelves. Later (Drop 2) it scans till slips and runs a simple budget. Every member sees the same household data on their own phone.

**The product is a trustworthy household record.** An allergen on a shopping list, or budget figures shown to someone who should not see them, is worse than any missing feature.

Phase 1 is the adult app only ("Feed the family"), built in two drops: **Drop 1 = Meals, Pantry (with photo stock-taking) and Shopping; Drop 2 = slips, budget and change-by-asking** (D-010). Only adults sign in. Kids are added by **name only**: no login, invite, email or phone (D-009). Do not build Phase 2 or 3 features (kids' app, chores, calendar, expenses, goals, documents, calorie coaching, budget upload). Do not start Drop 2 tasks until Drop 1 is released.

## Source of truth

| Document | Governs |
| --- | --- |
| `docs/planning/01-product/scope.md` | **Scope v1.0**: every Phase 1 requirement with an ID (e.g. AH-MEAL-04), business rules, acceptance criteria and the tasks that deliver them. Behaviour disputes are settled here |
| `docs/planning/01-product/phase1-scope.md` | One-page summary of what Phase 1 does and does not do |
| `docs/planning/01-product/decisions-log.md` | Decisions D-001 onwards. Newer entries win |
| `docs/planning/03-data-model/` | **Data Model v1.0**: every table and field, enums, relationships, indexes, constraints, tenancy, audit, retention, seed data, migration order. `schema.sql` there is **proposed and needs Jeandre's OK before any schema change is pushed** |
| `docs/planning/04-api/` | Endpoints and the permission each needs |
| `docs/planning/05-ai/` | AI tools, rule enforcement, photo stock-taking, slip reading (Drop 2), nudges (Drop 2), cost |
| `docs/planning/06-tasks/` | Build order. One task, one PR |
| `docs/planning/07-testing/` | Test plan and must-pass suites |
| `docs/planning/08-tech/` | Stack (**Proposed, pending Project Tech Planner review**) and open tech decisions |
| `docs/planning/design/*.png` | Screen concepts. Follow them for layout and look. Where they differ from the scope, the scope wins |

Do not invent behaviour that is not written down. If a task needs a rule that is not there, say so and stop.

## Stack (proposed, pending Tech Planner review)

- **Backend:** Go, `chi`, `pgx` + `sqlc` (no ORM, no query builder), `goose` migrations (forward-only), `testcontainers-go`.
- **Database:** Postgres 16 + pgvector.
- **Auth:** Logto (shared by all Arvi products, D-013), JWT verified in Go, as on Arvi Tradesman. Adults only. Collect minimal data: a name and a phone or email (D-012). POPIA first, designed to go global later.
- **AI:** orchestration in Go behind an `ai.Provider` interface; provider is open (T-02).
- **Files:** S3 (MinIO locally); Postgres stores object keys only.
- **App:** Flutter for iOS, Android and web; Riverpod; go_router. Online-first.

## Non-negotiable invariants

1. **Allergens never reach a list or a plate.** Every `list_item` insert goes through `AllergenGuard`; every meal plan slot passes the rules engine for every member eating it. `contains` and `may_contain` both block. Unknown allergen data fails closed in allergy households. The model is never the authority (`05-ai/rule-enforcement.md`).
2. **All diet rules are strict.** There is no "prefer not" tier.
3. **Permissions are enforced on the server and in the AI.** Every route declares `feature:level`; every AI tool is filtered before the model call and re-checked on execution. Hidden features return 404 and never appear in responses, cards, notifications, logs or AI answers.
4. **Household isolation.** Every household-owned row carries `household_id`; all access goes through `Store.Household(hid)`; composite FKs stop cross-household links.
5. **Stock is a ledger.** `stock_movement` is append-only; `pantry_item.qty_on_hand` is written only by `StockService` in the same transaction, and `RebuildPantryItem` always reproduces it.
6. **The AI proposes, people confirm.** Every AI-driven change is an `ai_action` confirmed by a member with the right permission at confirm time. **Shelf photos never auto-save:** detected items are proposals on a review list, and stock changes only when a member saves it. Photos are deleted after processing by default (D-016); unknown allergens are held (D-006).
7. **Numbers in code.** Money (integer cents), stock, totals and conversions are computed in Go, never by the model.
8. **Turning a module off breaks nothing else.** Budget off means no cost cap and no budget fields; everything else works. Slips and budget are `available = false` until Drop 2 and hidden from everyone.
9. **No bottom navigation bar.** Sidebar on web and tablet, drawer on mobile. Chat is home; the mic is always one tap away.

## Layering

```
routes (validate + declare permission) -> service (rules, transactions) -> repository (SQL only) -> database
AI tools -> services (never repositories)
```

## Flutter rules

- **No `setState`.** Use Riverpod (code generation).
- **Business logic always separate from screens:** `data/`, `domain/`, `presentation/`. Screens are `ConsumerWidget`s that watch and render. No `FutureBuilder`/`StreamBuilder` for app data.
- Colours, fonts and radius from `BrandTokens` via `buildAppTheme`; no screen names a colour.
- No `BottomNavigationBar`, `NavigationBar` or bottom tab bar. A widget test asserts this.
- 48 px touch targets; screen-reader labels on mic and camera.
- Follow the design PNGs; do not redesign.

## Testing

- Write the test first for anything touching allergens, diet rules, permissions, the stock ledger or money.
- Must-pass suites block merge: `07-testing/allergen-safety-tests.md`, `07-testing/permission-tests.md`, ledger, isolation.
- Integration tests use real Postgres in Docker, not mocks. AI tests use the fake provider, including deliberately unsafe model output.
- Every screen has an empty-state test (`07-testing/empty-states.md`).

## Conventions

- SQL `snake_case`, singular table names as in the data model. Go `gofmt`. Dart `camelCase`.
- Money in integer cents (ZAR). Dates shown as `14 Sep 2026`, times `15:30`, rands `R1,250`.
- South African English in all copy. No em dashes in user-facing copy.
- Synthetic test data only. Never put the founding household's real budget, slips, shelf photos or rules in the repo.

## Working rules

- **Small PRs, one task each** (`AH-0xx: title`), conventional commits. Plan first: list the files you will touch and wait for OK on anything beyond the task.
- **Schema changes need Jeandre's OK.** Migrations follow `03-data-model/`; anything not in it (new table, column, enum value, index change on a live table) is proposed first. Never edit an applied migration; write a new one.
- **Never commit secrets.** Use env vars and `.env.example`; check for credentials before every commit. No keys, tokens or passwords in code, tests, fixtures or docs.
- Do not add a dependency without saying why in the PR.
- Do not change the stack or patterns in `08-tech/` without flagging it; the Project Tech Planner owns those decisions.
- Never push to `main` or merge without Jeandre's go-ahead.
- End each task with a short summary: what changed, where, and which acceptance boxes are ticked.

## Build order

Follow `06-tasks/README.md`. Start with AH-001 to AH-009 (scaffold, database, adult sign-in, household and members with kids by name only, permissions and feature flags, enforcement, allergens, diet rules, rules engine). Nothing in later milestones starts until AH-009's allergen tests are green. Drop 1 is AH-001 to AH-041; Drop 2 is AH-042 to AH-051.
