# 9. Shopping lists and prices

Built from the meal plan minus pantry stock, split into meat, monthly bulk and four weekly fresh lists, plus an extras list. Every insert into `list_item` goes through the AllergenGuard (D-001). Each weekly list carries a 'check these are finished or running low' section (D-002).

![Shopping lists and prices: tables and links (household links left out where every table has one).](diagrams/shopping.png)

*Shopping lists and prices: tables and links (household links left out where every table has one).* Source: `diagrams/shopping.mmd`

### `shopping_list`

One list for one period. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `kind` | list_kind | no |  |  | `meat`, `monthly`, `weekly`, `extras`. |
| `period_start` | date | no |  |  |  |
| `week_no` | smallint | yes |  |  | 1 to 5 for weekly lists. |
| `meal_plan_id` | uuid | yes |  | FK meal_plan | Source plan; null for extras. |
| `store_pref` | text | yes |  |  | e.g. `Checkers Sixty60`. |
| `status` | list_status | no | draft |  | `draft`, `active`, `done`, `archived`. |
| `generated_at` | timestamptz | yes |  |  |  |
| `rules_hash` | text | no |  |  | Allergen rules version the whole list was last checked with. A rules change triggers a re-check that removes newly unsafe items and logs them. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Index on (household_id, period_start, kind): Lists for a period.
- Foreign key indexes: meal_plan_id.

### `list_item`

A line on a list. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `list_id` | uuid | no |  | FK shopping_list |  |
| `product_id` | uuid | yes |  | FK product | Null only for free-text non-food items; free-text food is resolved first or held (see blocked_item). |
| `text` | text | no |  |  | Display text. |
| `qty` | numeric(12,3) | no |  |  |  |
| `unit` | unit | no |  |  |  |
| `source` | item_source | no | manual |  | `plan`, `manual`, `running_low`, `ai`. |
| `est_price_cents` | bigint | yes |  |  | From the latest price_point for the product. |
| `status` | item_status | no | open |  | `open`, `ticked` (in the trolley), `bought` (at home, restocked), `removed`. |
| `bought_qty` | numeric(12,3) | yes |  |  | What was actually bought; defaults to qty. Set by mark bought. |
| `bought_price_cents` | bigint | yes |  |  | Optional unit or total price typed by the member (becomes a manual price_point). |
| `bought_at` | timestamptz | yes |  |  |  |
| `bought_by` | uuid | yes |  | FK member |  |
| `stock_movement_id` | bigint | yes |  |  | The `purchase` movement written when marked bought (pantry restock without a slip). |
| `added_by` | uuid | yes |  | FK member |  |
| `ticked_by` | uuid | yes |  | FK member |  |
| `ticked_at` | timestamptz | yes |  |  |  |
| `allergen_checked_hash` | text | no |  |  | The rules hash the guard passed. NOT NULL for food items; a DB trigger rejects inserts without it (defence in depth). |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Index on (list_id, status): Open and ticked items.
- UNIQUE on (stock_movement_id) WHERE stock_movement_id IS NOT NULL: One restock movement per item (no double counting).
- Foreign key indexes: household_id; product_id; bought_by; added_by; ticked_by.
- Check `list_item_bought_qty`: `status <> 'bought' OR bought_qty IS NOT NULL`. Mark bought records the quantity (D-015).
- Check `list_item_price_nonneg`: `bought_price_cents IS NULL OR bought_price_cents >= 0`. Prices in cents, never negative.

### `list_check_item`

The weekly 'check these are finished or running low' section. **Tenancy:** Household-owned through its parent `shopping_list`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `list_id` | uuid | no |  | FK shopping_list | A weekly list. |
| `pantry_item_id` | uuid | no |  | FK pantry_item |  |
| `expected_remaining` | numeric(12,3) | no |  |  | What the plan and ledger think is left (zero or under low_level). |
| `reason` | text | no |  |  | e.g. 'Used in 4 meals since the last shop'. |
| `answer` | check_answer | no | unanswered |  | `unanswered`, `still_have`, `running_low`, `finished`. |
| `answered_by` | uuid | yes |  | FK member |  |
| `resulting_list_item_id` | uuid | yes |  | FK list_item | Created when the answer is `running_low` or `finished`, through the AllergenGuard. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Foreign key indexes: list_id; pantry_item_id; answered_by; resulting_list_item_id.

### `blocked_item` [APPEND]

Every attempt to put an unsafe or unverified item on a list. Owners see this in Family > Safety log. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `attempted_by` | uuid | yes |  | FK member | Null when the AI or list builder attempted it. |
| `via` | audit_via | no |  |  | `ui`, `ai`, `system`. |
| `list_id` | uuid | yes |  | FK shopping_list |  |
| `product_id` | uuid | yes |  | FK product |  |
| `raw_text` | text | no |  |  |  |
| `reason` | block_reason | no |  |  | `allergen_contains`, `allergen_may_contain`, `allergen_unknown`, `unresolved_food`. |
| `allergen_codes` | text[] | no | '{}' |  |  |
| `member_ids` | uuid[] | no | '{}' |  | [SPI] Which members' rules triggered it. |
| `resolution` | block_resolution | no | blocked |  | `blocked` (default) or `verified_safe_and_added`. The table is append-only: when an owner confirms the tags and the item is added, a second row is written with `verified_safe_and_added`, never an update. |
| `at` | timestamptz | no | now() |  |  |

- Foreign key indexes: household_id; attempted_by; list_id; product_id.

### `price_point` [APPEND]

Price history. Drop 1 fills it from the optional price typed when an item is marked bought; Drop 2 adds slip prices. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | bigint | no | identity | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `product_id` | uuid | no |  | FK product |  |
| `source` | price_source | no |  |  | `manual`, `receipt`. |
| `store` | text | yes |  |  |  |
| `unit_price_cents` | bigint | no |  |  |  |
| `pack_size` | numeric(12,3) | yes |  |  |  |
| `pack_unit` | unit | yes |  |  |  |
| `observed_on` | date | no |  |  |  |
| `list_item_id` | uuid | yes |  | FK list_item | Set when entered through mark bought. |
| `receipt_line_id` | uuid | yes |  |  | Drop 2. The foreign key to `receipt_line` is added by the Drop 2 migration. |

- Index on (product_id, observed_on DESC): Price history.
- Foreign key indexes: household_id; list_item_id.
- Check `price_nonneg`: `unit_price_cents >= 0`. Never negative.


