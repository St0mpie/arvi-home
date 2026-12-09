# 19. Migration order

Forward-only migrations with goose, one file per step. Drop 2 migrations are written only after Drop 1 ships. **Every migration needs Jeandre's OK before it is pushed** (CLAUDE.md rule).

| No. | Name | Contents | Drop | Task |
| --- | --- | --- | --- | --- |
| 0001 | Extensions and helpers | pgcrypto, citext, vector; `set_updated_at()` function; `append_only()` function | Drop 1 | AH-002 |
| 0002 | Enums (Drop 1) | All enum types used by Drop 1 tables | Drop 1 | AH-002 |
| 0003 | Core | app_user, household, member, invite, feature, household_feature, role_default_permission, member_permission, consent_record, audit_log; deferred FK household.primary_owner_member_id | Drop 1 | AH-002, AH-004, AH-005 |
| 0004 | Reference seed | feature rows (slips and budget `available = false`), role_default_permission, allergen list | Drop 1 | AH-005, AH-007 |
| 0005 | Food reference and diet rules | ingredient, ingredient_component, ingredient_allergen, product, product_allergen, product_alias, diet_rule, diet_profile; ingredient and product seed (T-11) | Drop 1 | AH-007, AH-008 |
| 0006 | Chat, memory and AI | conversation, message, memory_fact (HNSW index), ai_action, ai_usage_daily, device, notification, reminder_schedule | Drop 1 | AH-013, AH-016, AH-018, AH-036 |
| 0007 | Recipes and meal plans | recipe, recipe_ingredient, meal_plan_settings, meal_plan, meal_slot, meal_slot_member | Drop 1 | AH-019, AH-020 |
| 0008 | Pantry and stock ledger | pantry_settings, pantry_item, stock_movement (append-only), stock_check, stock_check_line | Drop 1 | AH-024, AH-030 |
| 0009 | Photo stock-taking | stock_photo_session, stock_photo, stock_photo_item; FKs stock_check.photo_session_id and stock_check_line.stock_photo_item_id | Drop 1 | AH-026 |
| 0010 | Shopping | shopping_list, list_item (allergen guard trigger), list_check_item, blocked_item, price_point | Drop 1 | AH-032, AH-035 |
| 0011 | Drop 2 enums and slips | receipt, receipt_line; FK price_point.receipt_line_id | Drop 2 | AH-042 |
| 0012 | Budget | budget, budget_section, budget_category, budget_allocation, budget_change; FK receipt_line.budget_category_id; set feature.available = true for slips and budget at release | Drop 2 | AH-046 |

- Foreign keys between groups are added with ALTER TABLE after both tables exist (for example household.primary_owner_member_id, price_point.receipt_line_id).
- Each migration has a test that applies it to an empty database and to the previous state with synthetic data.
- The allergen trigger (0010) ships with its tests in the same PR (AH-009, AH-032).
- Switching slips and budget on is a data change at the Drop 2 release (AH-050), not a schema change.


