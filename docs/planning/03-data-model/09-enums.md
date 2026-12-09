# 12. Enums

52 enum types. Drop 2 enums (6) are created by migration 0011.

| Enum | Values | Used by |
| --- | --- | --- |
| `ai_action_status` | proposed, confirmed, rejected, expired, applied, failed | ai_action.status |
| `alias_source` | photo, slip, manual | product_alias.source |
| `allergen_presence` | contains, may_contain | ingredient_allergen.presence, product_allergen.presence |
| `allergen_status` | verified, ai_suggested, unknown | ingredient.allergen_status, product.allergen_status, stock_photo_item.allergen_status |
| `allergy_severity` | mild, severe, anaphylactic | diet_rule.severity |
| `audit_via` | ui, ai, system | audit_log.via, blocked_item.via, budget_change.via |
| `auto_deduct_mode` | off, on_plan_date, on_cooked_confirm | pantry_settings.auto_deduct |
| `block_reason` | allergen_contains, allergen_may_contain, allergen_unknown, unresolved_food | blocked_item.reason |
| `block_resolution` | blocked, verified_safe_and_added | blocked_item.resolution |
| `budget_section_kind [D2]` | income, fixed, variable, buffer, savings | budget_section.kind |
| `budget_source [D2]` | template, upload | budget.source |
| `budget_status [D2]` | draft, active, archived | budget.status |
| `change_scope [D2]` | this_month, from_this_month | budget_change.scope |
| `check_answer` | unanswered, still_have, running_low, finished | list_check_item.answer |
| `consent_purpose` | privacy_notice, health_data, child_data, voice_processing, images | consent_record.purpose |
| `device_platform` | ios, android, web | device.platform |
| `diet_rule_kind` | allergy, exclude, lifestyle | diet_rule.kind |
| `diff_kind` | same, increase, decrease, not_seen, new | stock_check_line.diff_kind, stock_photo_item.diff_kind |
| `household_plan` | beta, free, family, family_plus | household.plan |
| `item_source` | plan, manual, running_low, ai | list_item.source |
| `item_status` | open, ticked, bought, removed | list_item.status |
| `list_kind` | meat, monthly, weekly, extras | shopping_list.kind |
| `list_status` | draft, active, done, archived | shopping_list.status |
| `match_method` | alias, embedding, user, none | stock_photo_item.match_method, receipt_line.match_method |
| `meal_plan_status` | draft, validating, needs_choice, active, archived | meal_plan.status |
| `meal_slot_kind` | breakfast, lunch, dinner, snack | meal_slot.slot |
| `member_role` | owner, adult, kid, helper | member.role, role_default_permission.role |
| `member_status` | active, invited, left | member.status |
| `message_author` | member, assistant, tool | message.author |
| `message_channel` | text, voice, photo | message.channel |
| `movement_kind` | initial, purchase, meal_use, check_adjust, waste, manual, reversal | stock_movement.kind |
| `pantry_origin` | manual, photo, bought, slip, check | pantry_item.created_via |
| `permission_level` | none, view, edit, manage | role_default_permission.level, member_permission.level |
| `photo_item_status` | proposed, confirmed, edited, rejected, added_by_member | stock_photo_item.status |
| `photo_purpose` | pantry_setup, monthly_check, restock | stock_photo_session.purpose |
| `photo_quality` | ok, blurry, dark, partial_view | stock_photo.quality |
| `photo_session_status` | capturing, processing, review, saved, cancelled, failed, expired | stock_photo_session.status |
| `photo_status` | uploaded, processed, failed, deleted | stock_photo.status |
| `price_source` | manual, receipt | price_point.source |
| `product_category` | fresh_produce, meat_fish, dairy_eggs, bakery, pantry_staples, tins_jars, frozen, snacks, drinks, baby, household, personal_care, other | product.category, stock_photo_item.category |
| `qty_basis` | counted, fill_estimate, unknown | stock_photo_item.qty_basis |
| `receipt_status [D2]` | uploaded, extracting, review, confirmed, rejected, failed | receipt.status |
| `recipe_source` | ai, user, import, seed | recipe.source |
| `reminder_kind` | weekly_shop, monthly_stock_check, month_end_budget | reminder_schedule.kind |
| `rule_target` | allergen, ingredient, food_tag | diet_rule.target_type |
| `slot_status` | planned, cooked, skipped, eating_out, needs_choice | meal_slot.status |
| `stock_check_method` | photo, voice, list | stock_check.method |
| `stock_check_status` | open, completed, skipped | stock_check.status |
| `storage_place` | pantry, fridge, freezer, other | pantry_item.place, stock_photo_session.places, stock_photo.place, stock_photo_item.place |
| `sum_check [D2]` | ok, mismatch, no_total | receipt.sum_check |
| `tag_source` | seed, label, user, ai | ingredient_allergen.source, product_allergen.source |
| `unit` | g, kg, ml, l, each, pack, tin, bottle, bag, bunch, dozen | product.default_unit, product.pack_unit, recipe_ingredient.unit, pantry_item.unit, stock_photo_item.unit, stock_photo_item.final_unit, list_item.unit, price_point.pack_unit |


