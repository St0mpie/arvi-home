# 8. Pantry and stock

What is in the cupboard, fridge and freezer. `pantry_item.qty_on_hand` is a projection of the append-only `stock_movement` ledger (same pattern as Tradesman inventory). Stock gets in three ways in Drop 1: photo stock-taking (D-011), marking shopping items bought, and manual or voice adjustments. The monthly stock check corrects drift (D-002) and is photo-first. Photos are temporary and nothing is saved until a member confirms the review list.

![Pantry and stock: tables and links (household links left out where every table has one).](diagrams/pantry.png)

*Pantry and stock: tables and links (household links left out where every table has one).* Source: `diagrams/pantry.mmd`

![Photo stock-taking tables.](diagrams/photo.png)

*Photo stock-taking tables.* Source: `diagrams/photo.mmd`

### `pantry_item`

One product at one place in the home. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `product_id` | uuid | no |  | FK product |  |
| `place` | storage_place | no |  |  | `pantry`, `fridge`, `freezer`, `other`. |
| `qty_on_hand` | numeric(12,3) | no | 0 |  | Projection. Only written by StockService in the same transaction as a movement. Rebuildable. |
| `unit` | unit | no |  |  |  |
| `low_level` | numeric(12,3) | yes |  |  | Below this, it is 'running low'. |
| `tracked` | boolean | no | true |  | False for 'always have' items (salt, oil): never deducted, never on lists unless asked. |
| `qty_is_estimate` | boolean | no | false |  | True while the quantity came from a photo estimate; cleared when someone counts it or confirms an exact number. |
| `created_via` | pantry_origin | no | manual |  | `manual`, `photo`, `bought`, `slip`, `check`. |
| `last_checked_at` | timestamptz | yes |  |  |  |
| `expires_on` | date | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- UNIQUE on (household_id, product_id, place) WHERE archived_at IS NULL: One pantry row per product and place.
- Foreign key indexes: product_id.
- Check `pantry_qty_nonneg`: `qty_on_hand >= 0`. Stock never negative (StockService clamps and logs).

### `stock_movement` [APPEND]

Append-only ledger. No UPDATE or DELETE grants for the API role. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | bigint | no | identity | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `pantry_item_id` | uuid | no |  | FK pantry_item |  |
| `kind` | movement_kind | no |  |  | `initial` (photo or manual set-up), `purchase` (mark bought or slip), `meal_use`, `check_adjust`, `waste`, `manual`, `reversal`. |
| `qty_delta` | numeric(12,3) | no |  |  | Signed, in the pantry item's unit. |
| `source_type` | text | yes |  |  | `list_item`, `stock_photo_item`, `receipt_line`, `meal_slot`, `stock_check_line`, `message`. |
| `source_id` | uuid | yes |  |  |  |
| `by_member_id` | uuid | yes |  | FK member | Null for system auto-deduct. |
| `at` | timestamptz | no | now() |  |  |

- Index on (pantry_item_id, at): Ledger replay (RebuildPantryItem).
- Foreign key indexes: household_id; by_member_id.
- Check `movement_nonzero`: `qty_delta <> 0`. No empty movements.

### `stock_check`

A monthly stock check (D-002). Normally just before the monthly plan and lists are built. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `period_month` | date | no |  |  | First day of the month it is for. |
| `status` | stock_check_status | no | open |  | `open`, `completed`, `skipped`. |
| `method` | stock_check_method | no |  |  | `photo`, `voice`, `list`. Photo is the default when the owner has photo stock-taking on. |
| `photo_session_id` | uuid | yes |  | FK stock_photo_session | The photo session that fed this check. |
| `started_by` | uuid | no |  | FK member |  |
| `completed_at` | timestamptz | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (household_id, period_month): One check per month.
- Foreign key indexes: photo_session_id; started_by.
- Check `stock_check_month`: `extract(day FROM period_month) = 1`. First day of the month.

### `stock_check_line`

One item the app expects to be there, and what the family says is there. **Tenancy:** Household-owned through its parent `stock_check`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `stock_check_id` | uuid | no |  | FK stock_check |  |
| `pantry_item_id` | uuid | no |  | FK pantry_item |  |
| `expected_qty` | numeric(12,3) | no |  |  |  |
| `counted_qty` | numeric(12,3) | yes |  |  | Null means not checked; list builder uses the estimate and says so. |
| `diff_kind` | diff_kind | yes |  |  | From a photo check: `same`, `increase`, `decrease`, `not_seen`, `new`. |
| `stock_photo_item_id` | uuid | yes |  | FK stock_photo_item |  |
| `confirmed_by` | uuid | yes |  | FK member |  |

- Foreign key indexes: stock_check_id; pantry_item_id; stock_photo_item_id; confirmed_by.

### `pantry_settings`

Per-household pantry behaviour. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `household_id` | uuid | no | gen_random_uuid() | PK, FK household |  |
| `stock_check_enabled` | boolean | no | true |  | The 'tick this setting' from the brief. Default true. |
| `stock_check_day` | smallint | no |  |  | Day of month, default 2 days before the budget month starts. |
| `auto_deduct` | auto_deduct_mode | no | on_cooked_confirm |  | `off`, `on_plan_date`, `on_cooked_confirm`. Default `on_cooked_confirm`. |
| `photo_stock_enabled` | boolean | no | true |  | Default true. Owner can switch photo stock-taking off (AI cost or privacy). |
| `keep_photos_until_review_done` | boolean | no | false |  | Default false: photos are deleted as soon as they have been read (D-016). If true, photos are kept only until the review is saved or cancelled, and at most 24 hours. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Check `pantry_check_day`: `stock_check_day BETWEEN 1 AND 28`. Day of month.

### `stock_photo_session`

One photo stock-taking run: pantry set-up, the monthly check, or a restock after shopping. Nothing is saved to the pantry until the member confirms the review list. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `purpose` | photo_purpose | no |  |  | `pantry_setup`, `monthly_check`, `restock`. |
| `places` | storage_place | no |  |  | Which places this session covers: pantry, fridge, freezer. |
| `stock_check_id` | uuid | yes |  | FK stock_check | Set for `monthly_check`. |
| `status` | photo_session_status | no | capturing |  | `capturing`, `processing`, `review`, `saved`, `cancelled`, `failed`, `expired`. Only `review` to `saved` writes stock. |
| `started_by` | uuid | no |  | FK member |  |
| `photo_count` | smallint | no | 0 |  | Soft limit 25 per session. |
| `items_detected` | int | no | 0 |  |  |
| `items_confirmed` | int | no | 0 |  |  |
| `model` | text | yes |  |  |  |
| `tokens_in` | int | no | 0 |  | Cost tracking (also rolled into `ai_usage_daily`). |
| `tokens_out` | int | no | 0 |  | Cost tracking (also rolled into `ai_usage_daily`). |
| `cost_microcents` | bigint | no | 0 |  |  |
| `images_deleted_at` | timestamptz | yes |  |  | Set when every image has been deleted. Default: right after extraction (D-016). |
| `saved_by` | uuid | yes |  | FK member |  |
| `saved_at` | timestamptz | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Index on (household_id, status): Open sessions.
- Index on (updated_at) WHERE status IN ('capturing', 'review'): Seven-day expiry job.
- Foreign key indexes: stock_check_id; started_by; saved_by.
- Check `photo_session_saved_by`: `status <> 'saved' OR (saved_by IS NOT NULL AND saved_at IS NOT NULL)`. A save always names the member who confirmed it.
- Check `photo_session_cap`: `photo_count <= 25`. 25 photos per session.

### `stock_photo`

One photo in a session. The image is temporary: `file_key` is cleared when it is deleted. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `session_id` | uuid | no |  | FK stock_photo_session |  |
| `place` | storage_place | no |  |  |  |
| `area_label` | text | no |  |  | What the member says it shows, e.g. `Fridge, top shelf`. Several photos can share an area (wide shots, close-ups). |
| `file_key` | text | yes |  |  | [ENC] S3 key of the temporary image (private bucket, SSE-KMS). Null once deleted. |
| `sha256` | text | no |  |  | Detects the same photo uploaded twice. |
| `quality` | photo_quality | no | ok |  | `ok`, `blurry`, `dark`, `partial_view`. Anything but `ok` asks the member to retake or accept. |
| `status` | photo_status | no | uploaded |  | `uploaded`, `processed`, `failed`, `deleted`. |
| `delete_after` | timestamptz | no |  |  | Process time, or at most 24 hours after upload if kept for review. |
| `deleted_at` | timestamptz | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  |  |

- UNIQUE on (session_id, sha256): Same photo uploaded twice.
- Index on (delete_after) WHERE deleted_at IS NULL: Retention worker.
- Foreign key indexes: household_id.
- Check `photo_deleted_no_key`: `status <> 'deleted' OR file_key IS NULL`. A deleted photo keeps no file key (D-016).

### `stock_photo_item`

One item the AI thinks it sees, or an item the member added or the diff flagged as not seen. Proposed until the member decides. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `session_id` | uuid | no |  | FK stock_photo_session |  |
| `photo_id` | uuid | yes |  | FK stock_photo | Null for items the member added by hand or items expected but not seen. |
| `raw_name` | text | no |  |  | What the AI read, e.g. `Koo baked beans`. |
| `size_text` | text | yes |  |  | e.g. `410 g tin`, `2 L`, `1 kg bag`. Null when unreadable. |
| `category` | product_category | no |  |  |  |
| `est_qty` | numeric(12,3) | no |  |  | Estimated quantity in `unit`. |
| `unit` | unit | no |  |  |  |
| `qty_basis` | qty_basis | no |  |  | `counted` (packs seen), `fill_estimate` (e.g. half a bag), `unknown`. |
| `confidence` | numeric(3,2) | no |  |  | 0 to 1, from the model. Under 0.70 sets `low_confidence`. |
| `flags` | text[] | no | '{}' |  | `low_confidence`, `label_unreadable`, `opaque_container`, `decanted`, `partly_hidden`, `seen_in_other_photo`. |
| `matched_product_id` | uuid | yes |  | FK product | Matched to the catalogue by alias, then embedding, then the member. |
| `match_method` | match_method | no |  |  | `alias`, `embedding`, `user`, `none`. |
| `allergen_status` | allergen_status | no | unknown |  | Copied from the matched product. A product created from this item starts `unknown` (D-006), so it is held until an adult confirms its allergens. |
| `allergen_warning` | uuid[] | no | '{}' |  | Members whose allergy rule matches the product's tags. Shown as a warning chip on the review list. |
| `place` | storage_place | no |  |  | Where the member says it lives. |
| `diff_kind` | diff_kind | yes |  |  | For a monthly check: `same`, `increase`, `decrease`, `not_seen`, `new`. `same` is hidden by default. |
| `expected_qty` | numeric(12,3) | yes |  |  | What the app thought was in stock, for the diff. |
| `status` | photo_item_status | no | proposed |  | `proposed`, `confirmed`, `edited`, `rejected`, `added_by_member`. |
| `final_name` | text | yes |  |  | What the member confirmed or edited it to. |
| `final_qty` | numeric(12,3) | yes |  |  |  |
| `final_unit` | unit | yes |  |  |  |
| `decided_by` | uuid | yes |  | FK member |  |
| `decided_at` | timestamptz | yes |  |  |  |
| `pantry_item_id` | uuid | yes |  | FK pantry_item | Set when saved. |
| `stock_movement_id` | bigint | yes |  |  | The `initial` or `check_adjust` movement written when saved. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Index on (session_id, status): Review list.
- Foreign key indexes: household_id; photo_id; matched_product_id; decided_by; pantry_item_id.
- Check `photo_item_confidence`: `confidence BETWEEN 0 AND 1`. Model confidence 0 to 1.
- Check `photo_item_saved_only_if_confirmed`: `pantry_item_id IS NULL OR status IN ('confirmed', 'edited', 'added_by_member')`. Never auto-save: only confirmed, edited or added items reach the pantry (D-011).
- Check `photo_item_movement_only_if_confirmed`: `stock_movement_id IS NULL OR status IN ('confirmed', 'edited', 'added_by_member')`. Same rule for the stock movement.


