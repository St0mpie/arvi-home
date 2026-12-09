# 10. Slips (Drop 2)

Ships in Drop 2. In Drop 1, pantry restocking uses photo stock-taking and mark bought instead. One engine for till slips and online order invoices. Lines are staged for review before anything touches pantry or budget (same pattern as Tradesman `stock_intakes`). A slip reconciles items already marked bought so stock is never counted twice.

![Slips (Drop 2): tables and links (household links left out where every table has one).](diagrams/slips.png)

*Slips (Drop 2): tables and links (household links left out where every table has one).* Source: `diagrams/slips.mmd`

### `receipt` [D2]

One slip or invoice. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `store` | text | yes |  |  |  |
| `purchased_at` | timestamptz | yes |  |  |  |
| `total_cents` | bigint | yes |  |  |  |
| `vat_cents` | bigint | yes |  |  |  |
| `file_keys` | text[] | no | '{}' |  | S3 object keys (several photos for long slips). [PI] may show loyalty card numbers; stored encrypted at rest. |
| `sha256` | text | no |  |  | Duplicate detection (unique per household) plus a fuzzy store+date+total check. |
| `status` | receipt_status | no | uploaded |  | `uploaded`, `extracting`, `review`, `confirmed`, `rejected`, `failed`. |
| `sum_check` | sum_check | yes |  |  | `ok`, `mismatch`, `no_total`. Mismatch forces review. |
| `scanned_by` | uuid | no |  | FK member |  |
| `extraction_model` | text | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (household_id, sha256): Duplicate slip detection.
- Foreign key indexes: scanned_by.

### `receipt_line` [D2]

One line on a slip. **Tenancy:** Household-owned through its parent `receipt`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `receipt_id` | uuid | no |  | FK receipt |  |
| `line_no` | smallint | no |  |  |  |
| `raw_text` | text | no |  |  | e.g. `FF MLK 2L`. |
| `product_id` | uuid | yes |  | FK product | Matched product. |
| `match_method` | match_method | no |  |  | `alias`, `embedding`, `user`, `none`. |
| `qty` | numeric(12,3) | no |  |  |  |
| `unit_price_cents` | bigint | no |  |  |  |
| `line_total_cents` | bigint | no |  |  |  |
| `discount_cents` | bigint | no | 0 |  |  |
| `budget_category_id` | uuid | yes |  | FK budget_category | Null when budget is off. |
| `add_to_pantry` | boolean | no | true |  | Default true for food. |
| `confidence` | numeric(3,2) | no |  |  |  |
| `needs_review` | boolean | no | false |  |  |
| `reconciled_list_item_id` | uuid | yes |  | FK list_item | Set when this line matches an item already marked bought (same product, within 3 days, quantity within 20 percent, D-015). The slip then attaches only the price; stock is not added again. |
| `stock_movement_id` | bigint | yes |  |  | The `purchase` movement written for this line. Null when reconciled or not added to the pantry. |

- UNIQUE on (receipt_id, line_no): Line order.
- UNIQUE on (reconciled_list_item_id) WHERE reconciled_list_item_id IS NOT NULL: A bought item is reconciled to one slip line only.
- Foreign key indexes: product_id; budget_category_id.
- Check `receipt_line_no_double_count`: `NOT (reconciled_list_item_id IS NOT NULL AND stock_movement_id IS NOT NULL)`. A reconciled line never adds stock again (D-015).
- Check `receipt_line_confidence`: `confidence BETWEEN 0 AND 1`. Model confidence 0 to 1.


