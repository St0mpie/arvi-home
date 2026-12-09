# 7. Recipes and meal plans

A monthly plan of slots (breakfast, lunch, dinner, snack). One shared meal per slot, with per-member variations. A plan can only become `active` after the validator has passed every slot against every eating member's rules.

![Recipes and meal plans: tables and links (household links left out where every table has one).](diagrams/meals.png)

*Recipes and meal plans: tables and links (household links left out where every table has one).* Source: `diagrams/meals.mmd`

### `recipe`

A dish. Global or household-owned. **Tenancy:** Shared catalogue row when household_id is null; household-owned otherwise.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | yes |  | FK household |  |
| `name` | text | no |  |  |  |
| `steps_md` | text | no |  |  | Method in markdown. |
| `servings` | smallint | no |  |  |  |
| `prep_minutes` | smallint | no |  |  |  |
| `cook_minutes` | smallint | no |  |  |  |
| `tags` | text[] | no | '{}' |  | `quick`, `braai`, `lunchbox`, `freezer`, `kid_friendly`. |
| `source` | recipe_source | no |  |  | `ai`, `user`, `import`, `seed`. |
| `validated_ingredients` | boolean | no | false |  | True only when every ingredient resolves to an ingredient row (needed for rule checks). |
| `created_by` | uuid | yes |  | FK member |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- Foreign key indexes: household_id; created_by.

### `recipe_ingredient`

One line of a recipe. **Tenancy:** Household-owned through its parent `recipe`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `recipe_id` | uuid | no |  | FK recipe |  |
| `ingredient_id` | uuid | no |  | FK ingredient | Required. A recipe line that cannot be resolved blocks the recipe from plans. |
| `product_id` | uuid | yes |  | FK product | Optional preferred product. |
| `qty` | numeric(12,3) | no |  |  |  |
| `unit` | unit | no |  |  |  |
| `optional` | boolean | no | false |  | Optional lines are still rule-checked. |
| `note` | text | yes |  |  |  |

- Foreign key indexes: recipe_id; ingredient_id; product_id.

### `meal_plan_settings`

How this household likes plans built. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `household_id` | uuid | no | gen_random_uuid() | PK, FK household |  |
| `meals_to_plan` | text[] | no | '{}' |  | Default `breakfast`, `lunch`, `dinner`. |
| `max_cook_minutes_weekday` | smallint | yes |  |  |  |
| `repeat_after_days` | smallint | no | 10 |  | Default 10. |
| `fixed_slots_json` | jsonb | no |  |  | e.g. Friday dinner = braai. |
| `leftover_nights` | text[] | no | '{}' |  | Weekdays. |
| `use_budget_cap` | boolean | no | true |  | Ignored when budget is off or the planner member lacks budget view. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

### `meal_plan`

A plan for a period (normally a month). **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `period_start` | date | no |  |  |  |
| `period_end` | date | no |  |  |  |
| `status` | meal_plan_status | no | draft |  | `draft`, `validating`, `needs_choice`, `active`, `archived`. |
| `version` | int | no | 1 |  | Increments on every regeneration. |
| `validated_at` | timestamptz | yes |  |  | Set only by the validator. |
| `validation_report_json` | jsonb | no |  |  | Per-slot result and the rules checked (rules version hash). |
| `rules_hash` | text | no |  |  | Hash of the diet rules and allergen tags used. If rules change, the plan is re-validated before it is shown again. |
| `generated_by` | uuid | yes |  | FK member |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (household_id, period_start) WHERE status = 'active': One active plan per period.
- Foreign key indexes: generated_by.
- Check `meal_plan_dates`: `period_end >= period_start`. Valid period.

### `meal_slot`

One meal on one day. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `meal_plan_id` | uuid | no |  | FK meal_plan |  |
| `date` | date | no |  |  |  |
| `slot` | meal_slot_kind | no |  |  | `breakfast`, `lunch`, `dinner`, `snack`. |
| `recipe_id` | uuid | yes |  | FK recipe | Null when status is `eating_out` or `needs_choice`. |
| `locked` | boolean | no | false |  | Locked slots survive regeneration. |
| `status` | slot_status | no | planned |  | `planned`, `cooked`, `skipped`, `eating_out`, `needs_choice`. |
| `cooked_confirmed_by` | uuid | yes |  | FK member |  |
| `cooked_at` | timestamptz | yes |  |  | Triggers pantry auto-deduct. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (meal_plan_id, date, slot): One slot per meal per day.
- Foreign key indexes: household_id; recipe_id; cooked_confirmed_by.

### `meal_slot_member`

Who eats a slot and their variation. **Tenancy:** Household-owned through its parent `meal_slot`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `meal_slot_id` | uuid | no |  | PK, FK meal_slot | PK part 1. |
| `member_id` | uuid | no |  | PK, FK member | PK part 2. |
| `portion_factor` | numeric(4,2) | no |  |  | Default from member. |
| `swap_recipe_id` | uuid | yes |  | FK recipe | Side swap, e.g. cauliflower mash instead of potatoes. Validated too. |
| `note` | text | yes |  |  |  |

- Primary key: (meal_slot_id, member_id).
- Foreign key indexes: member_id; swap_recipe_id.


