# Rule enforcement design (D-001)

**The model is never trusted with safety.** It proposes meals and items; Go code decides what is allowed. A breach shown to a family is a P0 defect.

## Components

| Component | Where | Job |
| --- | --- | --- |
| Ingredient expansion | `internal/rules/expand.go` | Walk the taxonomy (`parent_id`) and composites (`ingredient_component`) recursively, cycle-safe, into the full set of ingredients and allergens with presence |
| `CheckRecipe(recipe, members)` | `internal/rules` | For each member eating: every recipe line (optional lines too) against allergy, exclude and lifestyle rules, plus active dated rules for the slot date |
| `CheckProduct(product, household)` | `internal/rules` | Product allergens (own tags plus its ingredient's) against **every** household member's allergies |
| `AllergenGuard` | `internal/shopping` | The only way to insert a `list_item`; calls `CheckProduct`; writes `blocked_item` on failure |
| Plan validator | `internal/meals` | Runs `CheckRecipe` for every slot and member variation; stores the report and `rules_hash` |
| DB backstop | migration | Trigger: food `list_item` rows need `allergen_checked_hash` equal to the household's current rules hash |
| Re-validation job | worker | On any rule or allergen-tag change: re-check active plans and open lists; remove unsafe items; notify owners |

## Decision table

| Case | Allergy in household (any member) | Dislike or lifestyle (member eats the slot) |
| --- | --- | --- |
| Product or ingredient `contains` allergen | Block from lists and meals | n/a |
| `may_contain` allergen | **Block** (D-001) | n/a |
| Allergen status `unknown` or `ai_suggested` | Hold in allergen tray until confirmed (D-006) | n/a |
| Ingredient matches a member's `exclude` rule (incl. taxonomy and composites) | n/a | Slot invalid for that member: swap their portion or the meal |
| Lifestyle tag clash (e.g. pork for halaal) | n/a | Same as exclude |
| Shopping list item that only one member excludes | Allowed (others eat it) | Allowed |
| Free text food item that cannot be resolved | Hold in tray (allergy households); add as text otherwise | - |
| Non-food item (dishwasher tablets) | Allowed | Allowed |

## Meal plan flow

```mermaid
flowchart TD
  A[Member asks for a plan] --> B[Context: members eating, rules, dated profiles, pantry, cap if allowed]
  B --> C[Model returns structured plan JSON]
  C --> D[Resolve every ingredient to the taxonomy]
  D -->|unresolved| R[Mark slot needs_choice or ask]
  D --> E[CheckRecipe per slot, per eating member, per swap]
  E -->|all pass| F[Store report and rules_hash, status draft]
  E -->|failures| G{Repair round below 3?}
  G -->|yes| H[Send only failing slots back with reasons]
  H --> C
  G -->|no| R
  F --> I[Member activates; activation re-checks rules_hash]
  R --> F
```

## Guarantees and how they are tested

| Guarantee | Test |
| --- | --- |
| No unsafe item can be inserted from UI, AI or list builder | Tests A-10 to A-20 hit all three paths |
| No unvalidated plan can be shown or activated | Activation and read endpoints reject plans without a matching `rules_hash` |
| Rules change after the fact | Adding an allergy removes newly unsafe items from open lists within the same request or job, and logs them |
| The model cannot bypass | Fake provider returns unsafe content and forced tool calls; nothing unsafe persists |
| Taxonomy depth | Property test with random trees and composites |

Disclaimer shown when the first allergy is added: "Arvi checks ingredients and labels we know about, but always read the packaging. Labels change."
