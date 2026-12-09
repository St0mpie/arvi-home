# Budget nudge logic (Drop 2)

Only when `budget` is on, and only to members with `budget:view`. Push text never contains amounts; amounts show in the app.

| Trigger | When | Message (in-app) | Push text |
| --- | --- | --- | --- |
| Grocery spend reaches 80% | On slip confirm | "Groceries: R3,600 of R4,500 used with 9 days to payday." | "Grocery budget update" |
| Grocery spend passes 100% | On slip confirm | "Groceries are R240 over. Want me to move money from another category?" (offers a `budget.move_allocation` proposal) | "Groceries are over budget" |
| Weekly shop estimate exceeds what is left | When the weekly reminder is built | "This week's list is about R820; R600 is left. Want a cheaper swap for two dinners?" | "This week's shop is over what's left" |
| Month end | 2 days before `budget_month_start_day` | "You spent R4,180 on groceries (planned R4,500). Suggest R4,300 next month?" (proposal) | "Month-end budget check" |
| Category with no allocation gets spend | On slip confirm | "R150 went to Pets, which has no budget. Add one?" | none |

## Rules

- All maths in Go with integer cents.
- Suggested next-month grocery amount: average of the last 3 months' actuals (or what exists), rounded to the nearest R50; never auto-applied.
- No more than one budget push per member per day; others stay in-app.
- Nudges stop when the member mutes them in Settings.
