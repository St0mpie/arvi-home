-- Arvi Home migration 0002: Drop 1 enums
-- Source: docs/planning/03-data-model/schema.sql (proposed v1.0) and
-- docs/planning/03-data-model/14-migration-order.md.
-- Forward-only. The Down section is intentionally empty.

-- Drop 2 enums are migration 0011 and are not created here.
-- +goose Up
CREATE TYPE ai_action_status AS ENUM ('proposed', 'confirmed', 'rejected', 'expired', 'applied', 'failed');
CREATE TYPE alias_source AS ENUM ('photo', 'slip', 'manual');
CREATE TYPE allergen_presence AS ENUM ('contains', 'may_contain');
CREATE TYPE allergen_status AS ENUM ('verified', 'ai_suggested', 'unknown');
CREATE TYPE allergy_severity AS ENUM ('mild', 'severe', 'anaphylactic');
CREATE TYPE audit_via AS ENUM ('ui', 'ai', 'system');
CREATE TYPE auto_deduct_mode AS ENUM ('off', 'on_plan_date', 'on_cooked_confirm');
CREATE TYPE block_reason AS ENUM ('allergen_contains', 'allergen_may_contain', 'allergen_unknown', 'unresolved_food');
CREATE TYPE block_resolution AS ENUM ('blocked', 'verified_safe_and_added');
CREATE TYPE check_answer AS ENUM ('unanswered', 'still_have', 'running_low', 'finished');
CREATE TYPE consent_purpose AS ENUM ('privacy_notice', 'health_data', 'child_data', 'voice_processing', 'images');
CREATE TYPE device_platform AS ENUM ('ios', 'android', 'web');
CREATE TYPE diet_rule_kind AS ENUM ('allergy', 'exclude', 'lifestyle');
CREATE TYPE diff_kind AS ENUM ('same', 'increase', 'decrease', 'not_seen', 'new');
CREATE TYPE household_plan AS ENUM ('beta', 'free', 'family', 'family_plus');
CREATE TYPE item_source AS ENUM ('plan', 'manual', 'running_low', 'ai');
CREATE TYPE item_status AS ENUM ('open', 'ticked', 'bought', 'removed');
CREATE TYPE list_kind AS ENUM ('meat', 'monthly', 'weekly', 'extras');
CREATE TYPE list_status AS ENUM ('draft', 'active', 'done', 'archived');
CREATE TYPE match_method AS ENUM ('alias', 'embedding', 'user', 'none');
CREATE TYPE meal_plan_status AS ENUM ('draft', 'validating', 'needs_choice', 'active', 'archived');
CREATE TYPE meal_slot_kind AS ENUM ('breakfast', 'lunch', 'dinner', 'snack');
CREATE TYPE member_role AS ENUM ('owner', 'adult', 'kid', 'helper');
CREATE TYPE member_status AS ENUM ('active', 'invited', 'left');
CREATE TYPE message_author AS ENUM ('member', 'assistant', 'tool');
CREATE TYPE message_channel AS ENUM ('text', 'voice', 'photo');
CREATE TYPE movement_kind AS ENUM ('initial', 'purchase', 'meal_use', 'check_adjust', 'waste', 'manual', 'reversal');
CREATE TYPE pantry_origin AS ENUM ('manual', 'photo', 'bought', 'slip', 'check');
CREATE TYPE permission_level AS ENUM ('none', 'view', 'edit', 'manage');
CREATE TYPE photo_item_status AS ENUM ('proposed', 'confirmed', 'edited', 'rejected', 'added_by_member');
CREATE TYPE photo_purpose AS ENUM ('pantry_setup', 'monthly_check', 'restock');
CREATE TYPE photo_quality AS ENUM ('ok', 'blurry', 'dark', 'partial_view');
CREATE TYPE photo_session_status AS ENUM ('capturing', 'processing', 'review', 'saved', 'cancelled', 'failed', 'expired');
CREATE TYPE photo_status AS ENUM ('uploaded', 'processed', 'failed', 'deleted');
CREATE TYPE price_source AS ENUM ('manual', 'receipt');
CREATE TYPE product_category AS ENUM ('fresh_produce', 'meat_fish', 'dairy_eggs', 'bakery', 'pantry_staples', 'tins_jars', 'frozen', 'snacks', 'drinks', 'baby', 'household', 'personal_care', 'other');
CREATE TYPE qty_basis AS ENUM ('counted', 'fill_estimate', 'unknown');
CREATE TYPE recipe_source AS ENUM ('ai', 'user', 'import', 'seed');
CREATE TYPE reminder_kind AS ENUM ('weekly_shop', 'monthly_stock_check', 'month_end_budget');
CREATE TYPE rule_target AS ENUM ('allergen', 'ingredient', 'food_tag');
CREATE TYPE slot_status AS ENUM ('planned', 'cooked', 'skipped', 'eating_out', 'needs_choice');
CREATE TYPE stock_check_method AS ENUM ('photo', 'voice', 'list');
CREATE TYPE stock_check_status AS ENUM ('open', 'completed', 'skipped');
CREATE TYPE storage_place AS ENUM ('pantry', 'fridge', 'freezer', 'other');
CREATE TYPE tag_source AS ENUM ('seed', 'label', 'user', 'ai');
CREATE TYPE unit AS ENUM ('g', 'kg', 'ml', 'l', 'each', 'pack', 'tin', 'bottle', 'bag', 'bunch', 'dozen');

-- +goose Down
-- Forward-only.
