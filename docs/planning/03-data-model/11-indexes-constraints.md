# 14. Indexes

150 indexes, including the unique constraints. Every foreign key has an index. Partial and special indexes are listed with their reason.

| Table | Kind | Columns | Condition | Why |
| --- | --- | --- | --- | --- |
| `app_user` | unique | auth_subject | - | From the field definition. |
| `app_user` | unique | email | - | From the field definition. |
| `app_user` | unique | phone | - | From the field definition. |
| `household` | index | primary_owner_member_id | - | Foreign key lookup. |
| `member` | index | user_id | - | Foreign key lookup. |
| `member` | unique | household_id | is_primary_owner | Exactly one primary owner per household. |
| `member` | unique | household_id, user_id | user_id IS NOT NULL | A login joins a household once. |
| `invite` | index | household_id | - | Foreign key lookup. |
| `invite` | index | member_id | - | Foreign key lookup. |
| `invite` | index | invited_by | - | Foreign key lookup. |
| `invite` | unique | token_hash | - | Token lookup. |
| `household_feature` | index | feature_code | - | Foreign key lookup. |
| `household_feature` | index | changed_by | - | Foreign key lookup. |
| `role_default_permission` | index | feature_code | - | Foreign key lookup. |
| `member_permission` | index | feature_code | - | Foreign key lookup. |
| `member_permission` | index | granted_by | - | Foreign key lookup. |
| `consent_record` | index | subject_member_id | - | Foreign key lookup. |
| `consent_record` | index | given_by_member_id | - | Foreign key lookup. |
| `consent_record` | index | household_id, subject_member_id, purpose | withdrawn_at IS NULL | Current consents. |
| `audit_log` | index | actor_member_id | - | Foreign key lookup. |
| `audit_log` | index | household_id, at DESC | - | Household history. |
| `conversation` | index | household_id | - | Foreign key lookup. |
| `conversation` | index | member_id | - | Foreign key lookup. |
| `message` | index | household_id | - | Foreign key lookup. |
| `message` | index | member_id | - | Foreign key lookup. |
| `message` | index | conversation_id, created_at | - | Conversation history. |
| `memory_fact` | index | feature_code | - | Foreign key lookup. |
| `memory_fact` | index | subject_member_id | - | Foreign key lookup. |
| `memory_fact` | index | source_message_id | - | Foreign key lookup. |
| `memory_fact` | index | confirmed_by | - | Foreign key lookup. |
| `memory_fact` | index | superseded_by | - | Foreign key lookup. |
| `memory_fact` | hnsw | embedding vector_cosine_ops | - | Similarity search (pgvector). |
| `memory_fact` | index | household_id, feature_code | superseded_by IS NULL | Current facts per feature, filtered by permission. |
| `ai_action` | index | conversation_id | - | Foreign key lookup. |
| `ai_action` | index | proposed_for_member_id | - | Foreign key lookup. |
| `ai_action` | index | feature_code | - | Foreign key lookup. |
| `ai_action` | index | decided_by | - | Foreign key lookup. |
| `ai_action` | index | household_id, status | status = 'proposed' | Pending confirm cards. |
| `device` | index | member_id | - | Foreign key lookup. |
| `device` | unique | push_token | push_token IS NOT NULL | Push token once. |
| `notification` | index | household_id | - | Foreign key lookup. |
| `notification` | index | feature_code | - | Foreign key lookup. |
| `notification` | index | member_id, created_at DESC | read_at IS NULL | Unread inbox. |
| `reminder_schedule` | index | household_id | - | Foreign key lookup. |
| `reminder_schedule` | index | next_run_at | enabled | Scheduler scan. |
| `allergen` | index | parent_code | - | Foreign key lookup. |
| `ingredient` | index | household_id | - | Foreign key lookup. |
| `ingredient` | index | parent_id | - | Foreign key lookup. |
| `ingredient` | unique | coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(name) | - | One name per catalogue (global or household). |
| `ingredient` | gin | aliases | - | Synonym and Afrikaans lookup. |
| `ingredient_component` | index | component_id | - | Foreign key lookup. |
| `ingredient_allergen` | index | allergen_code | - | Foreign key lookup. |
| `ingredient_allergen` | index | confirmed_by | - | Foreign key lookup. |
| `product` | index | household_id | - | Foreign key lookup. |
| `product` | index | ingredient_id | - | Foreign key lookup. |
| `product` | unique | coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(name), coalesce(brand, '') | - | No duplicate products. |
| `product_allergen` | index | allergen_code | - | Foreign key lookup. |
| `product_allergen` | index | confirmed_by | - | Foreign key lookup. |
| `product_alias` | index | household_id | - | Foreign key lookup. |
| `product_alias` | index | product_id | - | Foreign key lookup. |
| `product_alias` | index | confirmed_by | - | Foreign key lookup. |
| `product_alias` | unique | coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), source, coalesce(store, ''), lower(raw_text) | - | Learned names (photo, slip, manual). |
| `diet_rule` | index | member_id | - | Foreign key lookup. |
| `diet_rule` | index | allergen_code | - | Foreign key lookup. |
| `diet_rule` | index | ingredient_id | - | Foreign key lookup. |
| `diet_rule` | index | created_by | - | Foreign key lookup. |
| `diet_rule` | index | source_message_id | - | Foreign key lookup. |
| `diet_rule` | index | household_id, member_id | archived_at IS NULL | Active rules for the rules engine. |
| `diet_profile` | index | household_id | - | Foreign key lookup. |
| `diet_profile` | index | member_id, starts_on | archived_at IS NULL | Dated profiles. |
| `recipe` | index | household_id | - | Foreign key lookup. |
| `recipe` | index | created_by | - | Foreign key lookup. |
| `recipe_ingredient` | index | recipe_id | - | Foreign key lookup. |
| `recipe_ingredient` | index | ingredient_id | - | Foreign key lookup. |
| `recipe_ingredient` | index | product_id | - | Foreign key lookup. |
| `meal_plan` | index | generated_by | - | Foreign key lookup. |
| `meal_plan` | unique | household_id, period_start | status = 'active' | One active plan per period. |
| `meal_slot` | index | household_id | - | Foreign key lookup. |
| `meal_slot` | index | recipe_id | - | Foreign key lookup. |
| `meal_slot` | index | cooked_confirmed_by | - | Foreign key lookup. |
| `meal_slot` | unique | meal_plan_id, date, slot | - | One slot per meal per day. |
| `meal_slot_member` | index | member_id | - | Foreign key lookup. |
| `meal_slot_member` | index | swap_recipe_id | - | Foreign key lookup. |
| `pantry_item` | index | product_id | - | Foreign key lookup. |
| `pantry_item` | unique | household_id, product_id, place | archived_at IS NULL | One pantry row per product and place. |
| `stock_movement` | index | household_id | - | Foreign key lookup. |
| `stock_movement` | index | by_member_id | - | Foreign key lookup. |
| `stock_movement` | index | pantry_item_id, at | - | Ledger replay (RebuildPantryItem). |
| `stock_check` | index | photo_session_id | - | Foreign key lookup. |
| `stock_check` | index | started_by | - | Foreign key lookup. |
| `stock_check` | unique | household_id, period_month | - | One check per month. |
| `stock_check_line` | index | stock_check_id | - | Foreign key lookup. |
| `stock_check_line` | index | pantry_item_id | - | Foreign key lookup. |
| `stock_check_line` | index | stock_photo_item_id | - | Foreign key lookup. |
| `stock_check_line` | index | confirmed_by | - | Foreign key lookup. |
| `stock_photo_session` | index | stock_check_id | - | Foreign key lookup. |
| `stock_photo_session` | index | started_by | - | Foreign key lookup. |
| `stock_photo_session` | index | saved_by | - | Foreign key lookup. |
| `stock_photo_session` | index | household_id, status | - | Open sessions. |
| `stock_photo_session` | index | updated_at | status IN ('capturing', 'review') | Seven-day expiry job. |
| `stock_photo` | index | household_id | - | Foreign key lookup. |
| `stock_photo` | unique | session_id, sha256 | - | Same photo uploaded twice. |
| `stock_photo` | index | delete_after | deleted_at IS NULL | Retention worker. |
| `stock_photo_item` | index | household_id | - | Foreign key lookup. |
| `stock_photo_item` | index | photo_id | - | Foreign key lookup. |
| `stock_photo_item` | index | matched_product_id | - | Foreign key lookup. |
| `stock_photo_item` | index | decided_by | - | Foreign key lookup. |
| `stock_photo_item` | index | pantry_item_id | - | Foreign key lookup. |
| `stock_photo_item` | index | session_id, status | - | Review list. |
| `shopping_list` | index | meal_plan_id | - | Foreign key lookup. |
| `shopping_list` | index | household_id, period_start, kind | - | Lists for a period. |
| `list_item` | index | household_id | - | Foreign key lookup. |
| `list_item` | index | product_id | - | Foreign key lookup. |
| `list_item` | index | bought_by | - | Foreign key lookup. |
| `list_item` | index | added_by | - | Foreign key lookup. |
| `list_item` | index | ticked_by | - | Foreign key lookup. |
| `list_item` | index | list_id, status | - | Open and ticked items. |
| `list_item` | unique | stock_movement_id | stock_movement_id IS NOT NULL | One restock movement per item (no double counting). |
| `list_check_item` | index | list_id | - | Foreign key lookup. |
| `list_check_item` | index | pantry_item_id | - | Foreign key lookup. |
| `list_check_item` | index | answered_by | - | Foreign key lookup. |
| `list_check_item` | index | resulting_list_item_id | - | Foreign key lookup. |
| `blocked_item` | index | household_id | - | Foreign key lookup. |
| `blocked_item` | index | attempted_by | - | Foreign key lookup. |
| `blocked_item` | index | list_id | - | Foreign key lookup. |
| `blocked_item` | index | product_id | - | Foreign key lookup. |
| `price_point` | index | household_id | - | Foreign key lookup. |
| `price_point` | index | list_item_id | - | Foreign key lookup. |
| `price_point` | index | product_id, observed_on DESC | - | Price history. |
| `receipt` | index | scanned_by | - | Foreign key lookup. |
| `receipt` | unique | household_id, sha256 | - | Duplicate slip detection. |
| `receipt_line` | index | product_id | - | Foreign key lookup. |
| `receipt_line` | index | budget_category_id | - | Foreign key lookup. |
| `receipt_line` | unique | receipt_id, line_no | - | Line order. |
| `receipt_line` | unique | reconciled_list_item_id | reconciled_list_item_id IS NOT NULL | A bought item is reconciled to one slip line only. |
| `budget` | unique | household_id | status = 'active' | One active budget. |
| `budget_section` | index | budget_id | - | Foreign key lookup. |
| `budget_category` | index | household_id | - | Foreign key lookup. |
| `budget_category` | index | section_id | - | Foreign key lookup. |
| `budget_category` | index | earner_member_id | - | Foreign key lookup. |
| `budget_allocation` | index | household_id | - | Foreign key lookup. |
| `budget_allocation` | index | set_by | - | Foreign key lookup. |
| `budget_allocation` | index | change_id | - | Foreign key lookup. |
| `budget_allocation` | unique | category_id, month | - | One allocation per category per month. |
| `budget_change` | index | household_id | - | Foreign key lookup. |
| `budget_change` | index | budget_id | - | Foreign key lookup. |
| `budget_change` | index | proposed_by | - | Foreign key lookup. |
| `budget_change` | index | ai_action_id | - | Foreign key lookup. |
| `budget_change` | index | confirmed_by | - | Foreign key lookup. |
| `budget_change` | index | undoes_change_id | - | Foreign key lookup. |

## 15. Constraints and triggers

### 15.1 Check constraints

| Table | Name | Rule | Why |
| --- | --- | --- | --- |
| `app_user` | app_user_contact | `email IS NOT NULL OR phone IS NOT NULL` | Sign-in needs an email or a phone (D-012). |
| `household` | household_payday | `budget_month_start_day BETWEEN 1 AND 31` | Payday range. |
| `household` | household_currency | `currency = 'ZAR'` | Rands only in Phase 1. |
| `member` | member_kid_no_login | `role <> 'kid' OR user_id IS NULL` | Kids never have a login (D-009). |
| `member` | member_portion | `default_portion_factor > 0 AND default_portion_factor <= 3` | Sane portion factor. |
| `member` | member_primary_is_owner | `NOT is_primary_owner OR role = 'owner'` | The primary owner is an owner. |
| `diet_rule` | diet_rule_one_target | `num_nonnulls(allergen_code, ingredient_id, food_tag) = 1` | Exactly one target. |
| `diet_rule` | diet_rule_target_matches | `(target_type = 'allergen') = (allergen_code IS NOT NULL) AND (target_type = 'ingredient') = (ingredient_id IS NOT NULL) AND (target_type = 'food_tag') = (food_tag IS NOT NULL)` | Target column matches target_type. |
| `diet_rule` | diet_rule_severity | `severity IS NULL OR kind = 'allergy'` | Severity only on allergies. |
| `diet_profile` | diet_profile_dates | `ends_on IS NULL OR ends_on >= starts_on` | Valid date range. |
| `meal_plan` | meal_plan_dates | `period_end >= period_start` | Valid period. |
| `pantry_item` | pantry_qty_nonneg | `qty_on_hand >= 0` | Stock never negative (StockService clamps and logs). |
| `stock_movement` | movement_nonzero | `qty_delta <> 0` | No empty movements. |
| `stock_check` | stock_check_month | `extract(day FROM period_month) = 1` | First day of the month. |
| `pantry_settings` | pantry_check_day | `stock_check_day BETWEEN 1 AND 28` | Day of month. |
| `stock_photo_session` | photo_session_saved_by | `status <> 'saved' OR (saved_by IS NOT NULL AND saved_at IS NOT NULL)` | A save always names the member who confirmed it. |
| `stock_photo_session` | photo_session_cap | `photo_count <= 25` | 25 photos per session. |
| `stock_photo` | photo_deleted_no_key | `status <> 'deleted' OR file_key IS NULL` | A deleted photo keeps no file key (D-016). |
| `stock_photo_item` | photo_item_confidence | `confidence BETWEEN 0 AND 1` | Model confidence 0 to 1. |
| `stock_photo_item` | photo_item_saved_only_if_confirmed | `pantry_item_id IS NULL OR status IN ('confirmed', 'edited', 'added_by_member')` | Never auto-save: only confirmed, edited or added items reach the pantry (D-011). |
| `stock_photo_item` | photo_item_movement_only_if_confirmed | `stock_movement_id IS NULL OR status IN ('confirmed', 'edited', 'added_by_member')` | Same rule for the stock movement. |
| `list_item` | list_item_bought_qty | `status <> 'bought' OR bought_qty IS NOT NULL` | Mark bought records the quantity (D-015). |
| `list_item` | list_item_price_nonneg | `bought_price_cents IS NULL OR bought_price_cents >= 0` | Prices in cents, never negative. |
| `receipt_line` | receipt_line_no_double_count | `NOT (reconciled_list_item_id IS NOT NULL AND stock_movement_id IS NOT NULL)` | A reconciled line never adds stock again (D-015). |
| `receipt_line` | receipt_line_confidence | `confidence BETWEEN 0 AND 1` | Model confidence 0 to 1. |
| `budget_allocation` | allocation_month | `extract(day FROM month) = 1` | First day of the month. |
| `budget_allocation` | allocation_nonneg | `amount_cents >= 0` | No negative allocations. |
| `price_point` | price_nonneg | `unit_price_cents >= 0` | Never negative. |

### 15.2 Triggers

| Trigger | On | What it does |
| --- | --- | --- |
| `set_updated_at` | Every table with `updated_at` | Sets `updated_at = now()` on UPDATE. |
| `list_item_allergen_guard` | `list_item` BEFORE INSERT OR UPDATE OF product_id, status | Safety net under the AllergenGuard service (T-13, proposed). In a household with any active allergy rule: rejects a food item with no `product_id` (unresolved free text), rejects a food product whose allergen status is not `verified` (`unknown` or `ai_suggested`, D-006), and rejects a product that contains or may contain an allergen (including parent allergens and ingredient components) that an active member is allergic to. Raises SQLSTATE `P0001` with `allergen_block`; the API returns 409. |
| `append_only` | `stock_movement`, `audit_log`, `blocked_item`, `price_point` | Raises on UPDATE or DELETE, except DELETE inside the POPIA erase flow (role `arvi_home_erase` with `arvi.erase` set for the transaction). The API role also has no UPDATE or DELETE grant on these tables. |
| `consent_guard` | `consent_record` | Raises on DELETE (except inside the erase flow) and on any UPDATE except setting `withdrawn_at` once. |
| `invite_adults_only` | `invite` BEFORE INSERT | Rejects an invite whose member is a kid (D-009). |

### 15.3 The allergen safety net

The AllergenGuard service in Go is the main check (AH-009): it is the only code path that inserts a `list_item`, and it writes `blocked_item` when it refuses. The database trigger `list_item_allergen_guard` is the safety net under it (T-13, proposed), so a missed code path fails loudly instead of putting an unsafe item on a family's list.

- Runs BEFORE INSERT, and BEFORE UPDATE of `product_id` or `status`, on `list_item`. Removed items are ignored.
- Only applies in a household with at least one active allergy rule for an active member.
- Blocks a food item with no `product_id` (unresolved free text) with `allergen_block: unresolved_food`.
- Blocks a food product whose `allergen_status` is not `verified` (`unknown` or `ai_suggested`) with `allergen_block: allergen_unknown` (D-006).
- Blocks a product that contains or may contain an allergen any active member is allergic to, with `allergen_block: allergen_contains_or_may_contain` (D-001). `product_allergen_codes()` walks the product's own tags, its ingredient's tags, ingredient components recursively, and parent allergens (wheat counts as gluten).
- Non-food products (`is_food = false`) pass. The API maps SQLSTATE P0001 with `allergen_block` to HTTP 409 and the tray or refusal message.
- Checked during planning in an in-memory Postgres (PGlite): contains, may contain, unknown status and unresolved free text were all blocked; a verified safe product passed.

```sql
CREATE OR REPLACE FUNCTION list_item_allergen_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  v_allergy_household boolean;
  v_status allergen_status;
  v_is_food boolean;
BEGIN
  IF NEW.status = 'removed' THEN RETURN NEW; END IF;
  SELECT EXISTS (
    SELECT 1 FROM diet_rule r JOIN member m ON m.id = r.member_id
    WHERE r.household_id = NEW.household_id AND r.kind = 'allergy' AND r.archived_at IS NULL
      AND m.status = 'active' AND m.archived_at IS NULL
  ) INTO v_allergy_household;
  IF NOT v_allergy_household THEN RETURN NEW; END IF;
  IF NEW.product_id IS NULL THEN
    RAISE EXCEPTION 'allergen_block: unresolved_food' USING ERRCODE = 'P0001';
  END IF;
  SELECT allergen_status, is_food INTO v_status, v_is_food FROM product WHERE id = NEW.product_id;
  IF NOT v_is_food THEN RETURN NEW; END IF;
  IF v_status <> 'verified' THEN
    RAISE EXCEPTION 'allergen_block: allergen_unknown' USING ERRCODE = 'P0001';
  END IF;
  IF EXISTS (
    SELECT 1 FROM diet_rule r JOIN member m ON m.id = r.member_id
    WHERE r.household_id = NEW.household_id AND r.kind = 'allergy' AND r.archived_at IS NULL
      AND m.status = 'active' AND m.archived_at IS NULL
      AND r.allergen_code IN (SELECT product_allergen_codes(NEW.product_id))
  ) THEN
    RAISE EXCEPTION 'allergen_block: allergen_contains_or_may_contain' USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER trg_list_item_allergen_guard BEFORE INSERT OR UPDATE OF product_id, status ON list_item
  FOR EACH ROW EXECUTE FUNCTION list_item_allergen_guard();
```

### 15.4 Other guarantees enforced by the data

| Rule | How it is enforced |
| --- | --- |
| Kids never get a login or invite (D-009) | Check `member_kid_no_login`; trigger `invite_adults_only` |
| Sign-in needs only an email or a phone | Check `app_user_contact`; no other profile fields exist |
| Nothing from a photo is saved without a person | Check `photo_item_saved_only_if_confirmed`: a photo item can link to the pantry only when confirmed, edited or added by a member |
| Deleted photos leave no file key | Check `photo_deleted_no_key` |
| Stock is never counted twice | Unique `list_item.stock_movement_id`; check `receipt_line_no_double_count` |
| Stock history cannot be rewritten | `stock_movement` is append-only; quantities are rebuilt from it |
| Consent cannot be quietly removed | Trigger `consent_guard`: no delete, only `withdrawn_at` once |
| One household cannot reach another | Composite foreign keys on (household_id, id) |
| Money has no rounding errors | Integer cents everywhere |


