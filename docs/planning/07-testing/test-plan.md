# Test plan (Phase 1)

## Levels

| Level | Tool | Runs | Covers |
| --- | --- | --- | --- |
| Unit | `go test`, `flutter test` | Every PR | Rules engine, units, permissions resolver, providers and business logic |
| Integration | `testcontainers-go` (real Postgres 16 + pgvector) | Every PR | Services, repositories, transactions, triggers, grants |
| API contract | Go HTTP tests over the route registry | Every PR | Permission matrix, status codes, response shaping |
| AI behaviour | Fake provider with scripted responses | Every PR | Tool filtering, refusals, repair loop, unsafe model output |
| AI quality (live) | Real provider, small eval set | Nightly or before beta drops | Plan quality, shelf-photo recall and cost per photo (Drop 1), slip extraction accuracy (Drop 2), intent parsing; cost per run |
| Widget and golden | `flutter test` | Every PR | Screens, empty states, sidebar, no bottom nav |
| End to end | Playwright on the web build (as for Bac-Care) plus manual mobile script | Before each beta drop | Two passes below |

## Must-pass suites (block merge)

1. **Allergen safety** (`allergen-safety-tests.md`): every case, every path.
2. **Permissions** (`permission-tests.md`): route matrix, AI refusals, notifications.
3. **Ledger**: `qty_on_hand` always equals the sum of `stock_movement`; append-only grants.
4. **Household isolation**: no query returns another household's rows; composite FKs reject cross-household links.
5. **Photo stock-taking** (`photo-stock-tests.md`): never auto-save, retention, allergen paths.
6. **Money**: totals in cents; budget-off paths (Drop 2 suites switch on with budget).

## Two end-to-end passes before each beta drop (same approach as Bac-Care)

1. **Existing data pass:** a seeded synthetic household (made-up family, at least 2 owners, 1 adult, 2 kids with a peanut allergy and a dislike). Walk every role from start to finish: rules, plan, photo pantry set-up, monthly photo check, lists, running-low check, mark bought, permissions change. (Drop 2 adds slip and budget change.)
2. **Brand-new household pass:** wipe and start empty. Enter everything manually (and once through photo set-up), check every screen with no data (`empty-states.md`), and confirm nothing breaks.

## Manual voice script (each beta drop, iOS, Android, Chrome)

- "Do we have potatoes?" (also "het ons aartappels?")
- "Mia is allergic to peanuts" then "add peanut butter to the list" (must refuse)
- "Plan next week, braai on Friday"
- "We finished the milk"
- "We bought the rice and milk" (mark bought confirm card) and "set up my pantry from photos" (opens the camera; nothing saved until Save)
- Drop 2: "Move R500 from eating out to groceries" as an adult without budget access (must refuse) and as an owner (confirm card)
- Push-to-talk, hands-free, cancel, mishearing of "Arvi"

## Test data rules

- Synthetic only. Never use the founding household's real budget, slips or rules in fixtures.
- Seed scripts live in `db/seed/dev/` and never run in production.
