# AI tools (function calling)

The Go backend owns orchestration, as on Tradesman: the model is stateless, each call pulls context from Postgres, returns structured JSON, and anything that changes data becomes an `ai_action` proposal that a person confirms. Provider is an open decision (T-02); code against the `ai.Provider` interface.

## How a turn works

1. Resolve member and effective permissions.
2. Build the tool list: **only tools whose `feature:level` the member holds** are sent to the model.
3. Build context: household summary, the member's own rules, today's plan, relevant memory facts, all filtered by permission. Budget figures are never in the context of a member without `budget:view`.
4. Try the data-only fast path (simple lookups) before calling the model.
5. Model replies or calls tools. The executor **re-checks permission** for every call (the model can invent a tool name or arguments).
6. Read tools run immediately. Write tools create an `ai_action` with a preview; the app shows a confirm card.
7. On confirm, permission is checked again, then the service applies the change (and the rules engine runs where relevant).

Tools for `slips` and `budget` are only offered once Drop 2 switches those features on (`feature.available`). Vision is also used for shelf photos in Drop 1; that call is made by the photo service, not by a chat tool (see `photo-stock-taking.md`).

## Tool list

| Tool | Kind | Needs | Does |
| --- | --- | --- | --- |
| `pantry.lookup` | read, data-only | pantry:view | Stock for a product or ingredient (synonyms, Afrikaans) |
| `pantry.adjust` | write | pantry:edit | Manual or waste movement |
| `pantry_photo.start` | write (opens a flow) | pantry:edit | Start a photo session (set-up, monthly check or restock) and open the camera. **Never saves**: stock changes only through the review list and the `save` route, which the model cannot call |
| `stock_check.start` | write | pantry:edit | Open this month's check (photo first) |
| `stock_check.record` | write | pantry:edit | Parse spoken quantities into check lines |
| `meals.read` | read, data-only | meals:view | Plan for a day, week or slot |
| `meals.generate_plan` | write (async) | meals:edit | Generate, validate, repair; plan stays draft until activated |
| `meals.swap_slot` / `meals.lock_slot` / `meals.set_variation` / `meals.mark_cooked` | write | meals:edit | Re-validated |
| `recipes.create` | write | meals:edit | Structured recipe; ingredients resolved |
| `diet.add_rule` / `diet.archive_rule` | write | meals:manage or self | Strict rules; consent check |
| `diet.list_rules` | read | meals:view or self | |
| `diet.set_profile` | write | meals:manage or self | Dated profile |
| `shopping.build_lists` | write (async) | shopping:edit | Lists through AllergenGuard |
| `shopping.add_item` | write | shopping:edit | Guarded; returns block reason |
| `shopping.read` / `shopping.export` | read | shopping:view | |
| `shopping.answer_checks` | write | shopping:edit | Running-low answers |
| `shopping.mark_bought` | write | shopping:edit | Items bought with quantities and optional price; confirm card shows the pantry changes |
| `slips.scan` (Drop 2) | write (async) | slips:edit | Extraction to staged lines |
| `slips.confirm` | write | slips:edit | Pantry, prices, grocery actuals |
| `prices.lookup` | read, data-only | shopping:view | Manual prices in Drop 1, slips in Drop 2 |
| `budget.read` (Drop 2) | read | budget:view | Planned, actual, left |
| `budget.setup` | write | budget:manage | Template sections and categories |
| `budget.move_allocation` / `budget.set_allocation` / `budget.undo` | write | budget:manage | Before and after; scope |
| `family.add_member` / `family.set_permission` / `family.set_feature` | write | owner | |
| `memory.save` / `memory.search` | write / read | chat:edit | Filtered by feature |

There is **no** tool that writes `list_item` or `meal_slot` without going through the services that call the rules engine. Tools call services, never repositories.

## Prompt rules (system prompt summary)

- Answer only from tool results and context; say "I don't know" rather than guess stock, prices or money.
- Never state or hint at budget figures unless `budget.read` was available and called.
- Diet rules and allergies are enforced by the app; the model should still avoid them, but the app is the authority.
- South African English, short answers, rands as `R1,250`.
- When a tool returns a block reason, repeat it plainly; do not offer workarounds for allergens.
