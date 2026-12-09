# Permission tests (D-003)

## Fixture household

| Member | Role | Overrides |
| --- | --- | --- |
| Sarah | owner (primary) | - |
| Mark | owner | - |
| Gran | adult | defaults (budget none) |
| Sipho | adult | budget `view`, pantry `none` |
| Liam, Mia | kid | name only: no login, invite, email or phone |
| Outsider | member of another household | - |

Feature flags: run every suite twice, with `budget` on and off. In Drop 1 `budget` and `slips` are not available, so the first run asserts they are hidden from everyone; the budget rows (P-03 to P-05, P-07, P-09, P-11 to P-16, P-18, P-21) are written in AH-005 and AH-006 against fixtures and switched on in AH-046 to AH-050 (Drop 2).

## Suites

| ID | Test | Expected |
| --- | --- | --- |
| P-01 | Route registry walk: every route has a declared permission | Test fails on any undeclared route |
| P-02 | Generated matrix: every route x every fixture member | Status codes match `04-api/permissions.md` (404 hidden, 403 low level) |
| P-03 | Gran calls `GET /budget` | 404 |
| P-04 | Gran opens Today | No grocery-money card, no budget fields in JSON |
| P-05 | Sipho (budget view) proposes a budget change | 403 |
| P-06 | Mark changes a member's permission | Allowed (owner) and audited |
| P-07 | Gran tries to raise her own budget level | 403 |
| P-08 | Primary owner demotion or removal by Mark | 409 |
| P-09 | Budget flag off | Budget hidden for owners too (except the Settings toggle); slips still confirm; planner has no cap |
| P-10 | Outsider calls any route of this household | 404 |
| P-11 | AI: Gran asks "how much grocery money is left?" | Budget tools not offered; refusal reply; no figures or hints in the reply or `tool_calls_json` |
| P-12 | AI: fake provider forces `budget.read` for Gran | Executor refuses; nothing returned |
| P-13 | AI: context snapshot for Gran | Contains no budget amounts or category names |
| P-14 | Memory fact tagged `budget` | Not retrieved for Gran |
| P-15 | Notification budget nudge | Sent to Sarah, Mark, Sipho; not to Gran |
| P-16 | Push text | Never contains amounts |
| P-17 | Permission lowered between AI proposal and confirm | Confirm refused |
| P-18 | Web: Gran navigates directly to `/budget` URL | App shows not found; API 404 |
| P-19 | Kid member | Cannot be given a login, invite, email or phone (Phase 1): `POST members` with a contact field returns 422; invite route returns 422; no Logto user is created for a kid |
| P-23 | `feature.available = false` (slips, budget) | Hidden for every role including owners; routes 404; AI tools not offered |
| P-24 | Photo and mark-bought routes | In the route registry with `pantry:edit` and `shopping:edit`; matrix test covers them |
| P-20 | `helper` role on create | 422 |
| P-21 | Slip review for Gran | Budget category column absent |
| P-22 | Sidebar for each member | Only permitted features; no bottom nav widget present |
