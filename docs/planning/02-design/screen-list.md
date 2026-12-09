# Screen list mapped to the concept PNGs

PNGs are in `../design/`. Each concept page shows a mobile and a web view. Build both from one responsive Flutter screen.

| # | Screen | Phase | PNG | Build in task | Phase 1 differences from the concept |
| --- | --- | --- | --- | --- | --- |
| - | Cover | - | `page-01-cover.png` | - | Reference for the Today composition and chips |
| - | Principles and open drawer | - | `page-02-principles-and-drawer.png` | AH-010 | Shows the mobile drawer open over chat: copy this pattern |
| S01 | Today | 1 (Drop 1) | `page-03-today.png` | AH-038 | Remove fetch times, chores and warranty cards. Grocery card arrives in Drop 2 and only shows with budget view. Add "running low this week" and "stock check due" cards |
| S02 | Meals | 1 (Drop 1) | `page-04-meals.png` | AH-023 | Calorie figures ("1,600 kcal") not shown in Phase 1. Swaps and portions shown |
| S03 | Pantry | 1 (Drop 1) | `page-05-pantry.png` | AH-031, AH-030 | Stock check is monthly and photo-first; add "Take photos" entry and estimate markers. Photo screens are new (below) |
| S04 | Shopping | 1 (Drop 1) | `page-06-shopping.png` | AH-037 | Add the "check these are finished or running low" section at the top of weekly lists, the "I'm home: add what I bought" card, and a blocked-item banner for owners |
| S05 | Slip scan | 1 (Drop 2) | `page-07-slip-scan.png` | AH-045 | Budget category column only with budget view |
| S06 | Budget | 1 (Drop 2, basic) | `page-08-budget.png` | AH-049 | No upload button; owners only by default |
| S07 | Expenses | 3 | `page-09-expenses-phase3.png` | - | Not built |
| S08 | Goals | 3 | `page-10-goals-phase3.png` | - | Not built |
| S09 | Documents | 3 | `page-11-documents-phase3.png` | - | Not built |
| S10 | Calendar | 2 | `page-12-calendar-phase2.png` | - | Not built |
| S11 | Chores | 2 | `page-13-chores-phase2.png` | - | Not built |
| S12 | Family | 1 (Drop 1) | `page-14-family.png` | AH-011, AH-012 | All chips are strict rules (no "Prefers", no "Rather not"). "Who sees what" uses the four levels and lists adults only. Kid rows are a name and rules: no login, role label "Child", no "can add events", no age. No helper (Thandi) in Phase 1. "Sections you use" lists Phase 1 sections only |
| - | Phases overview | - | `page-15-phases-overview-outdated.png` | - | Outdated: see `01-product/phase1-scope.md` |

## Screens not in the concepts (design them in the same style)

| Screen | Task | Notes |
| --- | --- | --- |
| Sign in and sign up | AH-003, AH-010 | Same dark style; Logto hosted sign-in with email or phone only |
| Onboarding (privacy notice, household, members with kids by name, rules, invite adults, pantry set-up) | AH-011, AH-029 | Chat-led with tappable steps; pantry step skippable |
| Settings (sections, voice, notifications, privacy, export, delete, photo stock-taking on/off and keep-photos option) | AH-012, AH-040 | |
| Who sees what (per member) | AH-012 | Owner only |
| Safety log (blocked items) | AH-032 | Owner only, under Family |
| Photo capture (Pantry, Fridge, Freezer, one shelf at a time, retake) | AH-029 | Guided prompts; several photos per area; progress per area |
| Photo review list (confidence chips, allergen warnings, needs-a-check group, edit, reject, add, Save) | AH-029 | Nothing saved until Save; summary after |
| Monthly check: changed since last time, running low, not seen | AH-030 | Same review list; "Same as before (N)" collapsed |
| Stock check (voice and tick-list alternative) | AH-030 | Tick-list with plus and minus; voice prompt at top |
| "I'm home" mark bought card | AH-035, AH-037 | Ticked items with quantity and optional price |
| Recipe card | AH-019, AH-023 | Ingredients, method, "safe for" member avatars |
| Notifications inbox | AH-036 | |
| Confirm card (inline) | AH-014 | Before and after, Confirm, Cancel |
