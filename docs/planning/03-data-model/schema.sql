-- Arvi Home Phase 1: proposed schema v1.0 (26 Nov 2026)
-- STATUS: PROPOSED. Needs Jeandre's OK before any schema change is pushed or any migration is applied.
-- Generated from the same source as the Data Model v1.0 document and 03-data-model/*.md, so they always match.
-- Split into goose migrations in the order shown (0001 to 0012). Drop 2 migrations (0011, 0012) are written after Drop 1 ships.
-- Postgres 16+ with pgvector. All times are timestamptz (UTC). Money is bigint cents (ZAR).

-- ===== 0001 Extensions and helpers =====
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS vector;

CREATE OR REPLACE FUNCTION set_updated_at() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at := now(); RETURN NEW; END $$;

CREATE OR REPLACE FUNCTION append_only() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  -- The POPIA erase flow (AH-040) runs as arvi_home_erase and sets arvi.erase = 'on' for its transaction only.
  IF TG_OP = 'DELETE' AND current_setting('arvi.erase', true) = 'on' THEN RETURN OLD; END IF;
  RAISE EXCEPTION 'append_only: % is append-only', TG_TABLE_NAME USING ERRCODE = 'P0001';
END $$;

-- ===== 0002 Enums (Drop 1) =====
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

-- ===== 0003 Core =====
CREATE TABLE app_user (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  auth_subject text NOT NULL,
  email citext,
  phone text,
  display_name text NOT NULL,
  locale text NOT NULL DEFAULT 'en-ZA',
  last_login_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  CONSTRAINT app_user_contact CHECK (email IS NOT NULL OR phone IS NOT NULL)
);
CREATE TRIGGER trg_app_user_updated_at BEFORE UPDATE ON app_user FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE household (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  timezone text NOT NULL DEFAULT 'Africa/Johannesburg',
  currency char(3) NOT NULL DEFAULT 'ZAR',
  budget_month_start_day smallint NOT NULL DEFAULT 25,
  plan household_plan NOT NULL DEFAULT 'beta',
  primary_owner_member_id uuid,
  privacy_notice_version text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id),
  CONSTRAINT household_payday CHECK (budget_month_start_day BETWEEN 1 AND 31),
  CONSTRAINT household_currency CHECK (currency = 'ZAR')
);
CREATE TRIGGER trg_household_updated_at BEFORE UPDATE ON household FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE member (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  user_id uuid,
  display_name text NOT NULL,
  role member_role NOT NULL,
  is_primary_owner boolean NOT NULL DEFAULT false,
  eats_at_home boolean NOT NULL DEFAULT true,
  default_portion_factor numeric(4,2) NOT NULL DEFAULT 1.00,
  avatar_colour text NOT NULL,
  status member_status NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT member_kid_no_login CHECK (role <> 'kid' OR user_id IS NULL),
  CONSTRAINT member_portion CHECK (default_portion_factor > 0 AND default_portion_factor <= 3),
  CONSTRAINT member_primary_is_owner CHECK (NOT is_primary_owner OR role = 'owner')
);
CREATE TRIGGER trg_member_updated_at BEFORE UPDATE ON member FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE invite (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  member_id uuid NOT NULL,
  invited_by uuid NOT NULL,
  token_hash bytea NOT NULL,
  sent_to text,
  expires_at timestamptz NOT NULL DEFAULT now() + interval '7 days',
  accepted_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_invite_updated_at BEFORE UPDATE ON invite FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE feature (
  code text NOT NULL,
  name text NOT NULL,
  phase smallint NOT NULL,
  drop smallint,
  can_disable boolean NOT NULL,
  default_enabled boolean NOT NULL,
  sensitive boolean NOT NULL,
  available boolean NOT NULL DEFAULT true,
  depends_on text[] NOT NULL DEFAULT '{}',
  PRIMARY KEY (code)
);
CREATE TABLE household_feature (
  household_id uuid NOT NULL,
  feature_code text NOT NULL,
  enabled boolean NOT NULL DEFAULT true,
  changed_by uuid NOT NULL,
  changed_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (household_id, feature_code)
);
CREATE TABLE role_default_permission (
  role member_role NOT NULL,
  feature_code text NOT NULL,
  level permission_level NOT NULL,
  PRIMARY KEY (role, feature_code)
);
CREATE TABLE member_permission (
  member_id uuid NOT NULL,
  feature_code text NOT NULL,
  level permission_level NOT NULL,
  granted_by uuid NOT NULL,
  granted_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (member_id, feature_code)
);
CREATE TABLE consent_record (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  subject_member_id uuid NOT NULL,
  given_by_member_id uuid NOT NULL,
  purpose consent_purpose NOT NULL,
  notice_version text NOT NULL,
  given_at timestamptz NOT NULL DEFAULT now(),
  withdrawn_at timestamptz,
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TABLE audit_log (
  id bigint GENERATED ALWAYS AS IDENTITY,
  household_id uuid NOT NULL,
  actor_member_id uuid,
  via audit_via NOT NULL,
  action text NOT NULL,
  entity text NOT NULL,
  entity_id uuid,
  before_json jsonb,
  after_json jsonb,
  at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TABLE allergen (
  code text NOT NULL,
  name text NOT NULL,
  parent_code text,
  PRIMARY KEY (code)
);

ALTER TABLE role_default_permission ADD CONSTRAINT fk_role_default_permission_feature_code FOREIGN KEY (feature_code) REFERENCES feature (code);
ALTER TABLE household ADD CONSTRAINT fk_household_primary_owner_member_id FOREIGN KEY (primary_owner_member_id) REFERENCES member (id);
ALTER TABLE household ADD CONSTRAINT fk_household_archived_by FOREIGN KEY (archived_by) REFERENCES member (id);
ALTER TABLE household_feature ADD CONSTRAINT fk_household_feature_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE household_feature ADD CONSTRAINT fk_household_feature_feature_code FOREIGN KEY (feature_code) REFERENCES feature (code);
ALTER TABLE household_feature ADD CONSTRAINT fk_household_feature_changed_by FOREIGN KEY (household_id, changed_by) REFERENCES member (household_id, id);
ALTER TABLE consent_record ADD CONSTRAINT fk_consent_record_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE consent_record ADD CONSTRAINT fk_consent_record_subject_member_id FOREIGN KEY (household_id, subject_member_id) REFERENCES member (household_id, id);
ALTER TABLE consent_record ADD CONSTRAINT fk_consent_record_given_by_member_id FOREIGN KEY (household_id, given_by_member_id) REFERENCES member (household_id, id);
ALTER TABLE allergen ADD CONSTRAINT fk_allergen_parent_code FOREIGN KEY (parent_code) REFERENCES allergen (code);
ALTER TABLE invite ADD CONSTRAINT fk_invite_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE invite ADD CONSTRAINT fk_invite_member_id FOREIGN KEY (household_id, member_id) REFERENCES member (household_id, id);
ALTER TABLE invite ADD CONSTRAINT fk_invite_invited_by FOREIGN KEY (household_id, invited_by) REFERENCES member (household_id, id);
ALTER TABLE member ADD CONSTRAINT fk_member_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE member ADD CONSTRAINT fk_member_user_id FOREIGN KEY (user_id) REFERENCES app_user (id);
ALTER TABLE member ADD CONSTRAINT fk_member_archived_by FOREIGN KEY (household_id, archived_by) REFERENCES member (household_id, id);
ALTER TABLE audit_log ADD CONSTRAINT fk_audit_log_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE audit_log ADD CONSTRAINT fk_audit_log_actor_member_id FOREIGN KEY (household_id, actor_member_id) REFERENCES member (household_id, id);
ALTER TABLE member_permission ADD CONSTRAINT fk_member_permission_member_id FOREIGN KEY (member_id) REFERENCES member (id);
ALTER TABLE member_permission ADD CONSTRAINT fk_member_permission_feature_code FOREIGN KEY (feature_code) REFERENCES feature (code);
ALTER TABLE member_permission ADD CONSTRAINT fk_member_permission_granted_by FOREIGN KEY (granted_by) REFERENCES member (id);

CREATE UNIQUE INDEX ix_app_user_1 ON app_user (auth_subject);
CREATE UNIQUE INDEX ix_app_user_2 ON app_user (email);
CREATE UNIQUE INDEX ix_app_user_3 ON app_user (phone);
CREATE INDEX ix_household_1 ON household (primary_owner_member_id);
CREATE INDEX ix_member_1 ON member (user_id);
CREATE UNIQUE INDEX ix_member_2 ON member (household_id) WHERE is_primary_owner;
CREATE UNIQUE INDEX ix_member_3 ON member (household_id, user_id) WHERE user_id IS NOT NULL;
CREATE INDEX ix_invite_1 ON invite (household_id);
CREATE INDEX ix_invite_2 ON invite (member_id);
CREATE INDEX ix_invite_3 ON invite (invited_by);
CREATE UNIQUE INDEX ix_invite_4 ON invite (token_hash);
CREATE INDEX ix_household_feature_1 ON household_feature (feature_code);
CREATE INDEX ix_household_feature_2 ON household_feature (changed_by);
CREATE INDEX ix_role_default_permission_1 ON role_default_permission (feature_code);
CREATE INDEX ix_member_permission_1 ON member_permission (feature_code);
CREATE INDEX ix_member_permission_2 ON member_permission (granted_by);
CREATE INDEX ix_consent_record_1 ON consent_record (subject_member_id);
CREATE INDEX ix_consent_record_2 ON consent_record (given_by_member_id);
CREATE INDEX ix_consent_record_3 ON consent_record (household_id, subject_member_id, purpose) WHERE withdrawn_at IS NULL;
CREATE INDEX ix_audit_log_1 ON audit_log (actor_member_id);
CREATE INDEX ix_audit_log_2 ON audit_log (household_id, at DESC);
CREATE INDEX ix_allergen_1 ON allergen (parent_code);

CREATE TRIGGER trg_audit_log_append_only BEFORE UPDATE OR DELETE ON audit_log FOR EACH ROW EXECUTE FUNCTION append_only();

CREATE OR REPLACE FUNCTION consent_guard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    IF current_setting('arvi.erase', true) = 'on' THEN RETURN OLD; END IF;
    RAISE EXCEPTION 'consent_record rows are never deleted' USING ERRCODE = 'P0001';
  END IF;
  IF OLD.withdrawn_at IS NOT NULL OR (to_jsonb(NEW) - 'withdrawn_at') <> (to_jsonb(OLD) - 'withdrawn_at') THEN
    RAISE EXCEPTION 'consent_record: only withdrawn_at may be set, once' USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER trg_consent_guard BEFORE UPDATE OR DELETE ON consent_record FOR EACH ROW EXECUTE FUNCTION consent_guard();

CREATE OR REPLACE FUNCTION invite_adults_only() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF (SELECT role FROM member WHERE id = NEW.member_id) = 'kid' THEN
    RAISE EXCEPTION 'invite_adults_only: kids are added by name only (D-009)' USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER trg_invite_adults_only BEFORE INSERT ON invite FOR EACH ROW EXECUTE FUNCTION invite_adults_only();

-- ===== 0004 Reference seed =====
INSERT INTO feature (code, name, phase, drop, can_disable, default_enabled, sensitive, available, depends_on) VALUES
  ('today', 'Today', 1, 1, false, true, false, true, '{}'),
  ('chat', 'Chat', 1, 1, false, true, false, true, '{}'),
  ('family', 'Family', 1, 1, false, true, false, true, '{}'),
  ('meals', 'Meals', 1, 1, true, true, false, true, '{}'),
  ('pantry', 'Pantry', 1, 1, true, true, false, true, '{}'),
  ('shopping', 'Shopping', 1, 1, true, true, false, true, '{}'),
  ('slips', 'Slips', 1, 2, true, true, false, false, '{}'),
  ('budget', 'Budget', 1, 2, true, true, true, false, '{}');
INSERT INTO role_default_permission (role, feature_code, level) VALUES
  ('owner', 'today', 'manage'),
  ('adult', 'today', 'view'),
  ('kid', 'today', 'none'),
  ('helper', 'today', 'none'),
  ('owner', 'chat', 'manage'),
  ('adult', 'chat', 'edit'),
  ('kid', 'chat', 'none'),
  ('helper', 'chat', 'none'),
  ('owner', 'family', 'manage'),
  ('adult', 'family', 'view'),
  ('kid', 'family', 'none'),
  ('helper', 'family', 'none'),
  ('owner', 'meals', 'manage'),
  ('adult', 'meals', 'edit'),
  ('kid', 'meals', 'none'),
  ('helper', 'meals', 'none'),
  ('owner', 'pantry', 'manage'),
  ('adult', 'pantry', 'edit'),
  ('kid', 'pantry', 'none'),
  ('helper', 'pantry', 'none'),
  ('owner', 'shopping', 'manage'),
  ('adult', 'shopping', 'edit'),
  ('kid', 'shopping', 'none'),
  ('helper', 'shopping', 'none'),
  ('owner', 'slips', 'manage'),
  ('adult', 'slips', 'edit'),
  ('kid', 'slips', 'none'),
  ('helper', 'slips', 'none'),
  ('owner', 'budget', 'manage'),
  ('adult', 'budget', 'none'),
  ('kid', 'budget', 'none'),
  ('helper', 'budget', 'none');
INSERT INTO allergen (code, name, parent_code) VALUES
  ('gluten', 'Gluten (cereals containing gluten)', NULL),
  ('wheat', 'Wheat', 'gluten'),
  ('crustaceans', 'Crustaceans', NULL),
  ('molluscs', 'Molluscs', NULL),
  ('eggs', 'Eggs', NULL),
  ('fish', 'Fish', NULL),
  ('peanuts', 'Peanuts', NULL),
  ('soy', 'Soy', NULL),
  ('milk', 'Milk', NULL),
  ('tree_nuts', 'Tree nuts', NULL),
  ('sesame', 'Sesame', NULL),
  ('mustard', 'Mustard', NULL),
  ('celery', 'Celery', NULL),
  ('lupin', 'Lupin', NULL),
  ('sulphites', 'Sulphites', NULL);

-- ===== 0005 Food reference and diet rules =====  (ingredient and product seed loaded from a reviewed CSV, T-11)
CREATE TABLE ingredient (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid,
  name text NOT NULL,
  parent_id uuid,
  aliases text[] NOT NULL DEFAULT '{}',
  food_tags text[] NOT NULL DEFAULT '{}',
  allergen_status allergen_status NOT NULL DEFAULT 'unknown',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);
CREATE TRIGGER trg_ingredient_updated_at BEFORE UPDATE ON ingredient FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE ingredient_component (
  ingredient_id uuid NOT NULL,
  component_id uuid NOT NULL,
  PRIMARY KEY (ingredient_id, component_id)
);
CREATE TABLE ingredient_allergen (
  ingredient_id uuid NOT NULL,
  allergen_code text NOT NULL,
  presence allergen_presence NOT NULL,
  source tag_source NOT NULL,
  confirmed_by uuid,
  confirmed_at timestamptz,
  PRIMARY KEY (ingredient_id, allergen_code)
);
CREATE TABLE product (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid,
  name text NOT NULL,
  brand text,
  ingredient_id uuid,
  category product_category NOT NULL,
  default_unit unit NOT NULL,
  pack_size numeric(12,3),
  pack_unit unit,
  typical_weight_g numeric(10,2),
  shelf_life_days int,
  is_food boolean NOT NULL DEFAULT true,
  allergen_status allergen_status NOT NULL DEFAULT 'unknown',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);
CREATE TRIGGER trg_product_updated_at BEFORE UPDATE ON product FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE product_allergen (
  product_id uuid NOT NULL,
  allergen_code text NOT NULL,
  presence allergen_presence NOT NULL,
  source tag_source NOT NULL,
  confirmed_by uuid,
  confirmed_at timestamptz,
  PRIMARY KEY (product_id, allergen_code)
);
CREATE TABLE product_alias (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid,
  source alias_source NOT NULL,
  store text,
  raw_text text NOT NULL,
  product_id uuid NOT NULL,
  confirmed_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);
CREATE TRIGGER trg_product_alias_updated_at BEFORE UPDATE ON product_alias FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE diet_rule (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  member_id uuid NOT NULL,
  kind diet_rule_kind NOT NULL,
  target_type rule_target NOT NULL,
  allergen_code text,
  ingredient_id uuid,
  food_tag text,
  severity allergy_severity,
  note text,
  created_by uuid NOT NULL,
  source_message_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT diet_rule_one_target CHECK (num_nonnulls(allergen_code, ingredient_id, food_tag) = 1),
  CONSTRAINT diet_rule_target_matches CHECK ((target_type = 'allergen') = (allergen_code IS NOT NULL) AND (target_type = 'ingredient') = (ingredient_id IS NOT NULL) AND (target_type = 'food_tag') = (food_tag IS NOT NULL)),
  CONSTRAINT diet_rule_severity CHECK (severity IS NULL OR kind = 'allergy')
);
CREATE TRIGGER trg_diet_rule_updated_at BEFORE UPDATE ON diet_rule FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE diet_profile (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  member_id uuid NOT NULL,
  type text NOT NULL,
  starts_on date NOT NULL,
  ends_on date,
  rules_json jsonb NOT NULL,
  kcal_target int,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT diet_profile_dates CHECK (ends_on IS NULL OR ends_on >= starts_on)
);
CREATE TRIGGER trg_diet_profile_updated_at BEFORE UPDATE ON diet_profile FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE diet_profile ADD CONSTRAINT fk_diet_profile_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE diet_profile ADD CONSTRAINT fk_diet_profile_member_id FOREIGN KEY (household_id, member_id) REFERENCES member (household_id, id);
ALTER TABLE diet_profile ADD CONSTRAINT fk_diet_profile_archived_by FOREIGN KEY (household_id, archived_by) REFERENCES member (household_id, id);
ALTER TABLE product_allergen ADD CONSTRAINT fk_product_allergen_product_id FOREIGN KEY (product_id) REFERENCES product (id);
ALTER TABLE product_allergen ADD CONSTRAINT fk_product_allergen_allergen_code FOREIGN KEY (allergen_code) REFERENCES allergen (code);
ALTER TABLE product_allergen ADD CONSTRAINT fk_product_allergen_confirmed_by FOREIGN KEY (confirmed_by) REFERENCES member (id);
ALTER TABLE ingredient_component ADD CONSTRAINT fk_ingredient_component_ingredient_id FOREIGN KEY (ingredient_id) REFERENCES ingredient (id);
ALTER TABLE ingredient_component ADD CONSTRAINT fk_ingredient_component_component_id FOREIGN KEY (component_id) REFERENCES ingredient (id);
ALTER TABLE product ADD CONSTRAINT fk_product_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE product ADD CONSTRAINT fk_product_ingredient_id FOREIGN KEY (ingredient_id) REFERENCES ingredient (id);
ALTER TABLE ingredient ADD CONSTRAINT fk_ingredient_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE ingredient ADD CONSTRAINT fk_ingredient_parent_id FOREIGN KEY (parent_id) REFERENCES ingredient (id);
ALTER TABLE diet_rule ADD CONSTRAINT fk_diet_rule_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE diet_rule ADD CONSTRAINT fk_diet_rule_member_id FOREIGN KEY (household_id, member_id) REFERENCES member (household_id, id);
ALTER TABLE diet_rule ADD CONSTRAINT fk_diet_rule_allergen_code FOREIGN KEY (allergen_code) REFERENCES allergen (code);
ALTER TABLE diet_rule ADD CONSTRAINT fk_diet_rule_ingredient_id FOREIGN KEY (ingredient_id) REFERENCES ingredient (id);
ALTER TABLE diet_rule ADD CONSTRAINT fk_diet_rule_created_by FOREIGN KEY (household_id, created_by) REFERENCES member (household_id, id);
ALTER TABLE diet_rule ADD CONSTRAINT fk_diet_rule_archived_by FOREIGN KEY (household_id, archived_by) REFERENCES member (household_id, id);
ALTER TABLE ingredient_allergen ADD CONSTRAINT fk_ingredient_allergen_ingredient_id FOREIGN KEY (ingredient_id) REFERENCES ingredient (id);
ALTER TABLE ingredient_allergen ADD CONSTRAINT fk_ingredient_allergen_allergen_code FOREIGN KEY (allergen_code) REFERENCES allergen (code);
ALTER TABLE ingredient_allergen ADD CONSTRAINT fk_ingredient_allergen_confirmed_by FOREIGN KEY (confirmed_by) REFERENCES member (id);
ALTER TABLE product_alias ADD CONSTRAINT fk_product_alias_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE product_alias ADD CONSTRAINT fk_product_alias_product_id FOREIGN KEY (product_id) REFERENCES product (id);
ALTER TABLE product_alias ADD CONSTRAINT fk_product_alias_confirmed_by FOREIGN KEY (confirmed_by) REFERENCES member (id);

CREATE INDEX ix_ingredient_1 ON ingredient (household_id);
CREATE INDEX ix_ingredient_2 ON ingredient (parent_id);
CREATE UNIQUE INDEX ix_ingredient_3 ON ingredient (coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(name));
CREATE INDEX ix_ingredient_4 ON ingredient USING gin (aliases);
CREATE INDEX ix_ingredient_component_1 ON ingredient_component (component_id);
CREATE INDEX ix_ingredient_allergen_1 ON ingredient_allergen (allergen_code);
CREATE INDEX ix_ingredient_allergen_2 ON ingredient_allergen (confirmed_by);
CREATE INDEX ix_product_1 ON product (household_id);
CREATE INDEX ix_product_2 ON product (ingredient_id);
CREATE UNIQUE INDEX ix_product_3 ON product (coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(name), coalesce(brand, ''));
CREATE INDEX ix_product_allergen_1 ON product_allergen (allergen_code);
CREATE INDEX ix_product_allergen_2 ON product_allergen (confirmed_by);
CREATE INDEX ix_product_alias_1 ON product_alias (household_id);
CREATE INDEX ix_product_alias_2 ON product_alias (product_id);
CREATE INDEX ix_product_alias_3 ON product_alias (confirmed_by);
CREATE UNIQUE INDEX ix_product_alias_4 ON product_alias (coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), source, coalesce(store, ''), lower(raw_text));
CREATE INDEX ix_diet_rule_1 ON diet_rule (member_id);
CREATE INDEX ix_diet_rule_2 ON diet_rule (allergen_code);
CREATE INDEX ix_diet_rule_3 ON diet_rule (ingredient_id);
CREATE INDEX ix_diet_rule_4 ON diet_rule (created_by);
CREATE INDEX ix_diet_rule_5 ON diet_rule (source_message_id);
CREATE INDEX ix_diet_rule_6 ON diet_rule (household_id, member_id) WHERE archived_at IS NULL;
CREATE INDEX ix_diet_profile_1 ON diet_profile (household_id);
CREATE INDEX ix_diet_profile_2 ON diet_profile (member_id, starts_on) WHERE archived_at IS NULL;

-- ===== 0006 Chat, memory and AI =====
CREATE TABLE conversation (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  member_id uuid NOT NULL,
  title text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_conversation_updated_at BEFORE UPDATE ON conversation FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE message (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  author message_author NOT NULL,
  member_id uuid,
  channel message_channel NOT NULL DEFAULT 'text',
  text text NOT NULL,
  cards_json jsonb,
  tool_calls_json jsonb,
  tokens_in int NOT NULL DEFAULT 0,
  tokens_out int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TABLE memory_fact (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  feature_code text NOT NULL,
  subject_member_id uuid,
  kind text NOT NULL,
  text text NOT NULL,
  value_json jsonb,
  source_message_id uuid,
  confirmed_by uuid,
  embedding vector(1536) NOT NULL,
  superseded_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_memory_fact_updated_at BEFORE UPDATE ON memory_fact FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE ai_action (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  proposed_for_member_id uuid NOT NULL,
  tool text NOT NULL,
  feature_code text NOT NULL,
  args_json jsonb NOT NULL,
  preview_json jsonb NOT NULL,
  status ai_action_status NOT NULL DEFAULT 'proposed',
  decided_by uuid,
  decided_at timestamptz,
  expires_at timestamptz NOT NULL DEFAULT now() + interval '24 hours',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_ai_action_updated_at BEFORE UPDATE ON ai_action FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE ai_usage_daily (
  household_id uuid NOT NULL,
  day date NOT NULL,
  model text NOT NULL,
  calls int NOT NULL DEFAULT 0,
  tokens_in bigint NOT NULL DEFAULT 0,
  tokens_out bigint NOT NULL DEFAULT 0,
  audio_seconds int NOT NULL DEFAULT 0,
  cost_microcents bigint NOT NULL DEFAULT 0,
  PRIMARY KEY (household_id, day, model)
);
CREATE TABLE device (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  member_id uuid NOT NULL,
  platform device_platform NOT NULL,
  push_token text,
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);
CREATE TRIGGER trg_device_updated_at BEFORE UPDATE ON device FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE notification (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  member_id uuid NOT NULL,
  kind text NOT NULL,
  feature_code text NOT NULL,
  title text NOT NULL,
  body text NOT NULL,
  sent_at timestamptz,
  read_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_notification_updated_at BEFORE UPDATE ON notification FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE reminder_schedule (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  kind reminder_kind NOT NULL,
  rrule text NOT NULL,
  recipient_member_ids uuid[] NOT NULL DEFAULT '{}',
  next_run_at timestamptz NOT NULL,
  enabled boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_reminder_schedule_updated_at BEFORE UPDATE ON reminder_schedule FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE device ADD CONSTRAINT fk_device_member_id FOREIGN KEY (member_id) REFERENCES member (id);
ALTER TABLE notification ADD CONSTRAINT fk_notification_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE notification ADD CONSTRAINT fk_notification_member_id FOREIGN KEY (household_id, member_id) REFERENCES member (household_id, id);
ALTER TABLE notification ADD CONSTRAINT fk_notification_feature_code FOREIGN KEY (feature_code) REFERENCES feature (code);
ALTER TABLE memory_fact ADD CONSTRAINT fk_memory_fact_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE memory_fact ADD CONSTRAINT fk_memory_fact_feature_code FOREIGN KEY (feature_code) REFERENCES feature (code);
ALTER TABLE memory_fact ADD CONSTRAINT fk_memory_fact_subject_member_id FOREIGN KEY (household_id, subject_member_id) REFERENCES member (household_id, id);
ALTER TABLE memory_fact ADD CONSTRAINT fk_memory_fact_source_message_id FOREIGN KEY (household_id, source_message_id) REFERENCES message (household_id, id);
ALTER TABLE memory_fact ADD CONSTRAINT fk_memory_fact_confirmed_by FOREIGN KEY (household_id, confirmed_by) REFERENCES member (household_id, id);
ALTER TABLE memory_fact ADD CONSTRAINT fk_memory_fact_superseded_by FOREIGN KEY (household_id, superseded_by) REFERENCES memory_fact (household_id, id);
ALTER TABLE message ADD CONSTRAINT fk_message_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE message ADD CONSTRAINT fk_message_conversation_id FOREIGN KEY (household_id, conversation_id) REFERENCES conversation (household_id, id);
ALTER TABLE message ADD CONSTRAINT fk_message_member_id FOREIGN KEY (household_id, member_id) REFERENCES member (household_id, id);
ALTER TABLE ai_usage_daily ADD CONSTRAINT fk_ai_usage_daily_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE diet_rule ADD CONSTRAINT fk_diet_rule_source_message_id FOREIGN KEY (household_id, source_message_id) REFERENCES message (household_id, id);
ALTER TABLE reminder_schedule ADD CONSTRAINT fk_reminder_schedule_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE conversation ADD CONSTRAINT fk_conversation_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE conversation ADD CONSTRAINT fk_conversation_member_id FOREIGN KEY (household_id, member_id) REFERENCES member (household_id, id);
ALTER TABLE conversation ADD CONSTRAINT fk_conversation_archived_by FOREIGN KEY (household_id, archived_by) REFERENCES member (household_id, id);
ALTER TABLE ai_action ADD CONSTRAINT fk_ai_action_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE ai_action ADD CONSTRAINT fk_ai_action_conversation_id FOREIGN KEY (household_id, conversation_id) REFERENCES conversation (household_id, id);
ALTER TABLE ai_action ADD CONSTRAINT fk_ai_action_proposed_for_member_id FOREIGN KEY (household_id, proposed_for_member_id) REFERENCES member (household_id, id);
ALTER TABLE ai_action ADD CONSTRAINT fk_ai_action_feature_code FOREIGN KEY (feature_code) REFERENCES feature (code);
ALTER TABLE ai_action ADD CONSTRAINT fk_ai_action_decided_by FOREIGN KEY (household_id, decided_by) REFERENCES member (household_id, id);

CREATE INDEX ix_conversation_1 ON conversation (household_id);
CREATE INDEX ix_conversation_2 ON conversation (member_id);
CREATE INDEX ix_message_1 ON message (household_id);
CREATE INDEX ix_message_2 ON message (member_id);
CREATE INDEX ix_message_3 ON message (conversation_id, created_at);
CREATE INDEX ix_memory_fact_1 ON memory_fact (feature_code);
CREATE INDEX ix_memory_fact_2 ON memory_fact (subject_member_id);
CREATE INDEX ix_memory_fact_3 ON memory_fact (source_message_id);
CREATE INDEX ix_memory_fact_4 ON memory_fact (confirmed_by);
CREATE INDEX ix_memory_fact_5 ON memory_fact (superseded_by);
CREATE INDEX ix_memory_fact_6 ON memory_fact USING hnsw (embedding vector_cosine_ops);
CREATE INDEX ix_memory_fact_7 ON memory_fact (household_id, feature_code) WHERE superseded_by IS NULL;
CREATE INDEX ix_ai_action_1 ON ai_action (conversation_id);
CREATE INDEX ix_ai_action_2 ON ai_action (proposed_for_member_id);
CREATE INDEX ix_ai_action_3 ON ai_action (feature_code);
CREATE INDEX ix_ai_action_4 ON ai_action (decided_by);
CREATE INDEX ix_ai_action_5 ON ai_action (household_id, status) WHERE status = 'proposed';
CREATE INDEX ix_device_1 ON device (member_id);
CREATE UNIQUE INDEX ix_device_2 ON device (push_token) WHERE push_token IS NOT NULL;
CREATE INDEX ix_notification_1 ON notification (household_id);
CREATE INDEX ix_notification_2 ON notification (feature_code);
CREATE INDEX ix_notification_3 ON notification (member_id, created_at DESC) WHERE read_at IS NULL;
CREATE INDEX ix_reminder_schedule_1 ON reminder_schedule (household_id);
CREATE INDEX ix_reminder_schedule_2 ON reminder_schedule (next_run_at) WHERE enabled;

-- ===== 0007 Recipes and meal plans =====
CREATE TABLE recipe (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid,
  name text NOT NULL,
  steps_md text NOT NULL,
  servings smallint NOT NULL,
  prep_minutes smallint NOT NULL,
  cook_minutes smallint NOT NULL,
  tags text[] NOT NULL DEFAULT '{}',
  source recipe_source NOT NULL,
  validated_ingredients boolean NOT NULL DEFAULT false,
  created_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id)
);
CREATE TRIGGER trg_recipe_updated_at BEFORE UPDATE ON recipe FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE recipe_ingredient (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  recipe_id uuid NOT NULL,
  ingredient_id uuid NOT NULL,
  product_id uuid,
  qty numeric(12,3) NOT NULL,
  unit unit NOT NULL,
  optional boolean NOT NULL DEFAULT false,
  note text,
  PRIMARY KEY (id)
);
CREATE TABLE meal_plan_settings (
  household_id uuid NOT NULL DEFAULT gen_random_uuid(),
  meals_to_plan text[] NOT NULL DEFAULT '{}',
  max_cook_minutes_weekday smallint,
  repeat_after_days smallint NOT NULL DEFAULT 10,
  fixed_slots_json jsonb NOT NULL,
  leftover_nights text[] NOT NULL DEFAULT '{}',
  use_budget_cap boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (household_id)
);
CREATE TRIGGER trg_meal_plan_settings_updated_at BEFORE UPDATE ON meal_plan_settings FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE meal_plan (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  period_start date NOT NULL,
  period_end date NOT NULL,
  status meal_plan_status NOT NULL DEFAULT 'draft',
  version int NOT NULL DEFAULT 1,
  validated_at timestamptz,
  validation_report_json jsonb NOT NULL,
  rules_hash text NOT NULL,
  generated_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT meal_plan_dates CHECK (period_end >= period_start)
);
CREATE TRIGGER trg_meal_plan_updated_at BEFORE UPDATE ON meal_plan FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE meal_slot (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  meal_plan_id uuid NOT NULL,
  date date NOT NULL,
  slot meal_slot_kind NOT NULL,
  recipe_id uuid,
  locked boolean NOT NULL DEFAULT false,
  status slot_status NOT NULL DEFAULT 'planned',
  cooked_confirmed_by uuid,
  cooked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_meal_slot_updated_at BEFORE UPDATE ON meal_slot FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE meal_slot_member (
  meal_slot_id uuid NOT NULL,
  member_id uuid NOT NULL,
  portion_factor numeric(4,2) NOT NULL,
  swap_recipe_id uuid,
  note text,
  PRIMARY KEY (meal_slot_id, member_id)
);

ALTER TABLE meal_plan_settings ADD CONSTRAINT fk_meal_plan_settings_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE recipe ADD CONSTRAINT fk_recipe_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE recipe ADD CONSTRAINT fk_recipe_created_by FOREIGN KEY (created_by) REFERENCES member (id);
ALTER TABLE recipe ADD CONSTRAINT fk_recipe_archived_by FOREIGN KEY (archived_by) REFERENCES member (id);
ALTER TABLE meal_slot_member ADD CONSTRAINT fk_meal_slot_member_meal_slot_id FOREIGN KEY (meal_slot_id) REFERENCES meal_slot (id);
ALTER TABLE meal_slot_member ADD CONSTRAINT fk_meal_slot_member_member_id FOREIGN KEY (member_id) REFERENCES member (id);
ALTER TABLE meal_slot_member ADD CONSTRAINT fk_meal_slot_member_swap_recipe_id FOREIGN KEY (swap_recipe_id) REFERENCES recipe (id);
ALTER TABLE meal_plan ADD CONSTRAINT fk_meal_plan_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE meal_plan ADD CONSTRAINT fk_meal_plan_generated_by FOREIGN KEY (household_id, generated_by) REFERENCES member (household_id, id);
ALTER TABLE meal_slot ADD CONSTRAINT fk_meal_slot_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE meal_slot ADD CONSTRAINT fk_meal_slot_meal_plan_id FOREIGN KEY (household_id, meal_plan_id) REFERENCES meal_plan (household_id, id);
ALTER TABLE meal_slot ADD CONSTRAINT fk_meal_slot_recipe_id FOREIGN KEY (recipe_id) REFERENCES recipe (id);
ALTER TABLE meal_slot ADD CONSTRAINT fk_meal_slot_cooked_confirmed_by FOREIGN KEY (household_id, cooked_confirmed_by) REFERENCES member (household_id, id);
ALTER TABLE recipe_ingredient ADD CONSTRAINT fk_recipe_ingredient_recipe_id FOREIGN KEY (recipe_id) REFERENCES recipe (id);
ALTER TABLE recipe_ingredient ADD CONSTRAINT fk_recipe_ingredient_ingredient_id FOREIGN KEY (ingredient_id) REFERENCES ingredient (id);
ALTER TABLE recipe_ingredient ADD CONSTRAINT fk_recipe_ingredient_product_id FOREIGN KEY (product_id) REFERENCES product (id);

CREATE INDEX ix_recipe_1 ON recipe (household_id);
CREATE INDEX ix_recipe_2 ON recipe (created_by);
CREATE INDEX ix_recipe_ingredient_1 ON recipe_ingredient (recipe_id);
CREATE INDEX ix_recipe_ingredient_2 ON recipe_ingredient (ingredient_id);
CREATE INDEX ix_recipe_ingredient_3 ON recipe_ingredient (product_id);
CREATE INDEX ix_meal_plan_1 ON meal_plan (generated_by);
CREATE UNIQUE INDEX ix_meal_plan_2 ON meal_plan (household_id, period_start) WHERE status = 'active';
CREATE INDEX ix_meal_slot_1 ON meal_slot (household_id);
CREATE INDEX ix_meal_slot_2 ON meal_slot (recipe_id);
CREATE INDEX ix_meal_slot_3 ON meal_slot (cooked_confirmed_by);
CREATE UNIQUE INDEX ix_meal_slot_4 ON meal_slot (meal_plan_id, date, slot);
CREATE INDEX ix_meal_slot_member_1 ON meal_slot_member (member_id);
CREATE INDEX ix_meal_slot_member_2 ON meal_slot_member (swap_recipe_id);

-- ===== 0008 Pantry and stock ledger =====
CREATE TABLE pantry_settings (
  household_id uuid NOT NULL DEFAULT gen_random_uuid(),
  stock_check_enabled boolean NOT NULL DEFAULT true,
  stock_check_day smallint NOT NULL,
  auto_deduct auto_deduct_mode NOT NULL DEFAULT 'on_cooked_confirm',
  photo_stock_enabled boolean NOT NULL DEFAULT true,
  keep_photos_until_review_done boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (household_id),
  CONSTRAINT pantry_check_day CHECK (stock_check_day BETWEEN 1 AND 28)
);
CREATE TRIGGER trg_pantry_settings_updated_at BEFORE UPDATE ON pantry_settings FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE pantry_item (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  product_id uuid NOT NULL,
  place storage_place NOT NULL,
  qty_on_hand numeric(12,3) NOT NULL DEFAULT 0,
  unit unit NOT NULL,
  low_level numeric(12,3),
  tracked boolean NOT NULL DEFAULT true,
  qty_is_estimate boolean NOT NULL DEFAULT false,
  created_via pantry_origin NOT NULL DEFAULT 'manual',
  last_checked_at timestamptz,
  expires_on date,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT pantry_qty_nonneg CHECK (qty_on_hand >= 0)
);
CREATE TRIGGER trg_pantry_item_updated_at BEFORE UPDATE ON pantry_item FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE stock_movement (
  id bigint GENERATED ALWAYS AS IDENTITY,
  household_id uuid NOT NULL,
  pantry_item_id uuid NOT NULL,
  kind movement_kind NOT NULL,
  qty_delta numeric(12,3) NOT NULL,
  source_type text,
  source_id uuid,
  by_member_id uuid,
  at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT movement_nonzero CHECK (qty_delta <> 0)
);
CREATE TABLE stock_check (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  period_month date NOT NULL,
  status stock_check_status NOT NULL DEFAULT 'open',
  method stock_check_method NOT NULL,
  photo_session_id uuid,
  started_by uuid NOT NULL,
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT stock_check_month CHECK (extract(day FROM period_month) = 1)
);
CREATE TRIGGER trg_stock_check_updated_at BEFORE UPDATE ON stock_check FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE stock_check_line (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  stock_check_id uuid NOT NULL,
  pantry_item_id uuid NOT NULL,
  expected_qty numeric(12,3) NOT NULL,
  counted_qty numeric(12,3),
  diff_kind diff_kind,
  stock_photo_item_id uuid,
  confirmed_by uuid,
  PRIMARY KEY (id)
);

ALTER TABLE stock_movement ADD CONSTRAINT fk_stock_movement_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE stock_movement ADD CONSTRAINT fk_stock_movement_pantry_item_id FOREIGN KEY (household_id, pantry_item_id) REFERENCES pantry_item (household_id, id);
ALTER TABLE stock_movement ADD CONSTRAINT fk_stock_movement_by_member_id FOREIGN KEY (household_id, by_member_id) REFERENCES member (household_id, id);
ALTER TABLE stock_check_line ADD CONSTRAINT fk_stock_check_line_stock_check_id FOREIGN KEY (stock_check_id) REFERENCES stock_check (id);
ALTER TABLE stock_check_line ADD CONSTRAINT fk_stock_check_line_pantry_item_id FOREIGN KEY (pantry_item_id) REFERENCES pantry_item (id);
ALTER TABLE stock_check_line ADD CONSTRAINT fk_stock_check_line_confirmed_by FOREIGN KEY (confirmed_by) REFERENCES member (id);
ALTER TABLE stock_check ADD CONSTRAINT fk_stock_check_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE stock_check ADD CONSTRAINT fk_stock_check_started_by FOREIGN KEY (household_id, started_by) REFERENCES member (household_id, id);
ALTER TABLE pantry_settings ADD CONSTRAINT fk_pantry_settings_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE pantry_item ADD CONSTRAINT fk_pantry_item_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE pantry_item ADD CONSTRAINT fk_pantry_item_product_id FOREIGN KEY (product_id) REFERENCES product (id);
ALTER TABLE pantry_item ADD CONSTRAINT fk_pantry_item_archived_by FOREIGN KEY (household_id, archived_by) REFERENCES member (household_id, id);

CREATE INDEX ix_pantry_item_1 ON pantry_item (product_id);
CREATE UNIQUE INDEX ix_pantry_item_2 ON pantry_item (household_id, product_id, place) WHERE archived_at IS NULL;
CREATE INDEX ix_stock_movement_1 ON stock_movement (household_id);
CREATE INDEX ix_stock_movement_2 ON stock_movement (by_member_id);
CREATE INDEX ix_stock_movement_3 ON stock_movement (pantry_item_id, at);
CREATE INDEX ix_stock_check_1 ON stock_check (photo_session_id);
CREATE INDEX ix_stock_check_2 ON stock_check (started_by);
CREATE UNIQUE INDEX ix_stock_check_3 ON stock_check (household_id, period_month);
CREATE INDEX ix_stock_check_line_1 ON stock_check_line (stock_check_id);
CREATE INDEX ix_stock_check_line_2 ON stock_check_line (pantry_item_id);
CREATE INDEX ix_stock_check_line_3 ON stock_check_line (stock_photo_item_id);
CREATE INDEX ix_stock_check_line_4 ON stock_check_line (confirmed_by);

CREATE TRIGGER trg_stock_movement_append_only BEFORE UPDATE OR DELETE ON stock_movement FOR EACH ROW EXECUTE FUNCTION append_only();

-- ===== 0009 Photo stock-taking =====
CREATE TABLE stock_photo_session (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  purpose photo_purpose NOT NULL,
  places storage_place[] NOT NULL,
  stock_check_id uuid,
  status photo_session_status NOT NULL DEFAULT 'capturing',
  started_by uuid NOT NULL,
  photo_count smallint NOT NULL DEFAULT 0,
  items_detected int NOT NULL DEFAULT 0,
  items_confirmed int NOT NULL DEFAULT 0,
  model text,
  tokens_in int NOT NULL DEFAULT 0,
  tokens_out int NOT NULL DEFAULT 0,
  cost_microcents bigint NOT NULL DEFAULT 0,
  images_deleted_at timestamptz,
  saved_by uuid,
  saved_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT photo_session_saved_by CHECK (status <> 'saved' OR (saved_by IS NOT NULL AND saved_at IS NOT NULL)),
  CONSTRAINT photo_session_cap CHECK (photo_count <= 25)
);
CREATE TRIGGER trg_stock_photo_session_updated_at BEFORE UPDATE ON stock_photo_session FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE stock_photo (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  session_id uuid NOT NULL,
  place storage_place NOT NULL,
  area_label text NOT NULL,
  file_key text,
  sha256 text NOT NULL,
  quality photo_quality NOT NULL DEFAULT 'ok',
  status photo_status NOT NULL DEFAULT 'uploaded',
  delete_after timestamptz NOT NULL,
  deleted_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT photo_deleted_no_key CHECK (status <> 'deleted' OR file_key IS NULL)
);
CREATE TABLE stock_photo_item (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  session_id uuid NOT NULL,
  photo_id uuid,
  raw_name text NOT NULL,
  size_text text,
  category product_category NOT NULL,
  est_qty numeric(12,3) NOT NULL,
  unit unit NOT NULL,
  qty_basis qty_basis NOT NULL,
  confidence numeric(3,2) NOT NULL,
  flags text[] NOT NULL DEFAULT '{}',
  matched_product_id uuid,
  match_method match_method NOT NULL,
  allergen_status allergen_status NOT NULL DEFAULT 'unknown',
  allergen_warning uuid[] NOT NULL DEFAULT '{}',
  place storage_place NOT NULL,
  diff_kind diff_kind,
  expected_qty numeric(12,3),
  status photo_item_status NOT NULL DEFAULT 'proposed',
  final_name text,
  final_qty numeric(12,3),
  final_unit unit,
  decided_by uuid,
  decided_at timestamptz,
  pantry_item_id uuid,
  stock_movement_id bigint,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT photo_item_confidence CHECK (confidence BETWEEN 0 AND 1),
  CONSTRAINT photo_item_saved_only_if_confirmed CHECK (pantry_item_id IS NULL OR status IN ('confirmed', 'edited', 'added_by_member')),
  CONSTRAINT photo_item_movement_only_if_confirmed CHECK (stock_movement_id IS NULL OR status IN ('confirmed', 'edited', 'added_by_member'))
);
CREATE TRIGGER trg_stock_photo_item_updated_at BEFORE UPDATE ON stock_photo_item FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE stock_check_line ADD CONSTRAINT fk_stock_check_line_stock_photo_item_id FOREIGN KEY (stock_photo_item_id) REFERENCES stock_photo_item (id);
ALTER TABLE stock_check ADD CONSTRAINT fk_stock_check_photo_session_id FOREIGN KEY (household_id, photo_session_id) REFERENCES stock_photo_session (household_id, id);
ALTER TABLE stock_photo_session ADD CONSTRAINT fk_stock_photo_session_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE stock_photo_session ADD CONSTRAINT fk_stock_photo_session_stock_check_id FOREIGN KEY (household_id, stock_check_id) REFERENCES stock_check (household_id, id);
ALTER TABLE stock_photo_session ADD CONSTRAINT fk_stock_photo_session_started_by FOREIGN KEY (household_id, started_by) REFERENCES member (household_id, id);
ALTER TABLE stock_photo_session ADD CONSTRAINT fk_stock_photo_session_saved_by FOREIGN KEY (household_id, saved_by) REFERENCES member (household_id, id);
ALTER TABLE stock_photo ADD CONSTRAINT fk_stock_photo_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE stock_photo ADD CONSTRAINT fk_stock_photo_session_id FOREIGN KEY (household_id, session_id) REFERENCES stock_photo_session (household_id, id);
ALTER TABLE stock_photo_item ADD CONSTRAINT fk_stock_photo_item_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE stock_photo_item ADD CONSTRAINT fk_stock_photo_item_session_id FOREIGN KEY (household_id, session_id) REFERENCES stock_photo_session (household_id, id);
ALTER TABLE stock_photo_item ADD CONSTRAINT fk_stock_photo_item_photo_id FOREIGN KEY (household_id, photo_id) REFERENCES stock_photo (household_id, id);
ALTER TABLE stock_photo_item ADD CONSTRAINT fk_stock_photo_item_matched_product_id FOREIGN KEY (matched_product_id) REFERENCES product (id);
ALTER TABLE stock_photo_item ADD CONSTRAINT fk_stock_photo_item_decided_by FOREIGN KEY (household_id, decided_by) REFERENCES member (household_id, id);
ALTER TABLE stock_photo_item ADD CONSTRAINT fk_stock_photo_item_pantry_item_id FOREIGN KEY (household_id, pantry_item_id) REFERENCES pantry_item (household_id, id);

CREATE INDEX ix_stock_photo_session_1 ON stock_photo_session (stock_check_id);
CREATE INDEX ix_stock_photo_session_2 ON stock_photo_session (started_by);
CREATE INDEX ix_stock_photo_session_3 ON stock_photo_session (saved_by);
CREATE INDEX ix_stock_photo_session_4 ON stock_photo_session (household_id, status);
CREATE INDEX ix_stock_photo_session_5 ON stock_photo_session (updated_at) WHERE status IN ('capturing', 'review');
CREATE INDEX ix_stock_photo_1 ON stock_photo (household_id);
CREATE UNIQUE INDEX ix_stock_photo_2 ON stock_photo (session_id, sha256);
CREATE INDEX ix_stock_photo_3 ON stock_photo (delete_after) WHERE deleted_at IS NULL;
CREATE INDEX ix_stock_photo_item_1 ON stock_photo_item (household_id);
CREATE INDEX ix_stock_photo_item_2 ON stock_photo_item (photo_id);
CREATE INDEX ix_stock_photo_item_3 ON stock_photo_item (matched_product_id);
CREATE INDEX ix_stock_photo_item_4 ON stock_photo_item (decided_by);
CREATE INDEX ix_stock_photo_item_5 ON stock_photo_item (pantry_item_id);
CREATE INDEX ix_stock_photo_item_6 ON stock_photo_item (session_id, status);

-- ===== 0010 Shopping =====
CREATE TABLE shopping_list (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  kind list_kind NOT NULL,
  period_start date NOT NULL,
  week_no smallint,
  meal_plan_id uuid,
  store_pref text,
  status list_status NOT NULL DEFAULT 'draft',
  generated_at timestamptz,
  rules_hash text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_shopping_list_updated_at BEFORE UPDATE ON shopping_list FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE list_item (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  list_id uuid NOT NULL,
  product_id uuid,
  text text NOT NULL,
  qty numeric(12,3) NOT NULL,
  unit unit NOT NULL,
  source item_source NOT NULL DEFAULT 'manual',
  est_price_cents bigint,
  status item_status NOT NULL DEFAULT 'open',
  bought_qty numeric(12,3),
  bought_price_cents bigint,
  bought_at timestamptz,
  bought_by uuid,
  stock_movement_id bigint,
  added_by uuid,
  ticked_by uuid,
  ticked_at timestamptz,
  allergen_checked_hash text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT list_item_bought_qty CHECK (status <> 'bought' OR bought_qty IS NOT NULL),
  CONSTRAINT list_item_price_nonneg CHECK (bought_price_cents IS NULL OR bought_price_cents >= 0)
);
CREATE TRIGGER trg_list_item_updated_at BEFORE UPDATE ON list_item FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE list_check_item (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  list_id uuid NOT NULL,
  pantry_item_id uuid NOT NULL,
  expected_remaining numeric(12,3) NOT NULL,
  reason text NOT NULL,
  answer check_answer NOT NULL DEFAULT 'unanswered',
  answered_by uuid,
  resulting_list_item_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);
CREATE TRIGGER trg_list_check_item_updated_at BEFORE UPDATE ON list_check_item FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE blocked_item (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  attempted_by uuid,
  via audit_via NOT NULL,
  list_id uuid,
  product_id uuid,
  raw_text text NOT NULL,
  reason block_reason NOT NULL,
  allergen_codes text[] NOT NULL DEFAULT '{}',
  member_ids uuid[] NOT NULL DEFAULT '{}',
  resolution block_resolution NOT NULL DEFAULT 'blocked',
  at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TABLE price_point (
  id bigint GENERATED ALWAYS AS IDENTITY,
  household_id uuid NOT NULL,
  product_id uuid NOT NULL,
  source price_source NOT NULL,
  store text,
  unit_price_cents bigint NOT NULL,
  pack_size numeric(12,3),
  pack_unit unit,
  observed_on date NOT NULL,
  list_item_id uuid,
  receipt_line_id uuid,
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT price_nonneg CHECK (unit_price_cents >= 0)
);

ALTER TABLE blocked_item ADD CONSTRAINT fk_blocked_item_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE blocked_item ADD CONSTRAINT fk_blocked_item_attempted_by FOREIGN KEY (household_id, attempted_by) REFERENCES member (household_id, id);
ALTER TABLE blocked_item ADD CONSTRAINT fk_blocked_item_list_id FOREIGN KEY (household_id, list_id) REFERENCES shopping_list (household_id, id);
ALTER TABLE blocked_item ADD CONSTRAINT fk_blocked_item_product_id FOREIGN KEY (product_id) REFERENCES product (id);
ALTER TABLE list_item ADD CONSTRAINT fk_list_item_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE list_item ADD CONSTRAINT fk_list_item_list_id FOREIGN KEY (household_id, list_id) REFERENCES shopping_list (household_id, id);
ALTER TABLE list_item ADD CONSTRAINT fk_list_item_product_id FOREIGN KEY (product_id) REFERENCES product (id);
ALTER TABLE list_item ADD CONSTRAINT fk_list_item_bought_by FOREIGN KEY (household_id, bought_by) REFERENCES member (household_id, id);
ALTER TABLE list_item ADD CONSTRAINT fk_list_item_added_by FOREIGN KEY (household_id, added_by) REFERENCES member (household_id, id);
ALTER TABLE list_item ADD CONSTRAINT fk_list_item_ticked_by FOREIGN KEY (household_id, ticked_by) REFERENCES member (household_id, id);
ALTER TABLE shopping_list ADD CONSTRAINT fk_shopping_list_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE shopping_list ADD CONSTRAINT fk_shopping_list_meal_plan_id FOREIGN KEY (household_id, meal_plan_id) REFERENCES meal_plan (household_id, id);
ALTER TABLE price_point ADD CONSTRAINT fk_price_point_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE price_point ADD CONSTRAINT fk_price_point_product_id FOREIGN KEY (product_id) REFERENCES product (id);
ALTER TABLE price_point ADD CONSTRAINT fk_price_point_list_item_id FOREIGN KEY (household_id, list_item_id) REFERENCES list_item (household_id, id);
ALTER TABLE list_check_item ADD CONSTRAINT fk_list_check_item_list_id FOREIGN KEY (list_id) REFERENCES shopping_list (id);
ALTER TABLE list_check_item ADD CONSTRAINT fk_list_check_item_pantry_item_id FOREIGN KEY (pantry_item_id) REFERENCES pantry_item (id);
ALTER TABLE list_check_item ADD CONSTRAINT fk_list_check_item_answered_by FOREIGN KEY (answered_by) REFERENCES member (id);
ALTER TABLE list_check_item ADD CONSTRAINT fk_list_check_item_resulting_list_item_id FOREIGN KEY (resulting_list_item_id) REFERENCES list_item (id);

CREATE INDEX ix_shopping_list_1 ON shopping_list (meal_plan_id);
CREATE INDEX ix_shopping_list_2 ON shopping_list (household_id, period_start, kind);
CREATE INDEX ix_list_item_1 ON list_item (household_id);
CREATE INDEX ix_list_item_2 ON list_item (product_id);
CREATE INDEX ix_list_item_3 ON list_item (bought_by);
CREATE INDEX ix_list_item_4 ON list_item (added_by);
CREATE INDEX ix_list_item_5 ON list_item (ticked_by);
CREATE INDEX ix_list_item_6 ON list_item (list_id, status);
CREATE UNIQUE INDEX ix_list_item_7 ON list_item (stock_movement_id) WHERE stock_movement_id IS NOT NULL;
CREATE INDEX ix_list_check_item_1 ON list_check_item (list_id);
CREATE INDEX ix_list_check_item_2 ON list_check_item (pantry_item_id);
CREATE INDEX ix_list_check_item_3 ON list_check_item (answered_by);
CREATE INDEX ix_list_check_item_4 ON list_check_item (resulting_list_item_id);
CREATE INDEX ix_blocked_item_1 ON blocked_item (household_id);
CREATE INDEX ix_blocked_item_2 ON blocked_item (attempted_by);
CREATE INDEX ix_blocked_item_3 ON blocked_item (list_id);
CREATE INDEX ix_blocked_item_4 ON blocked_item (product_id);
CREATE INDEX ix_price_point_1 ON price_point (household_id);
CREATE INDEX ix_price_point_2 ON price_point (list_item_id);
CREATE INDEX ix_price_point_3 ON price_point (product_id, observed_on DESC);

CREATE TRIGGER trg_blocked_item_append_only BEFORE UPDATE OR DELETE ON blocked_item FOR EACH ROW EXECUTE FUNCTION append_only();
CREATE TRIGGER trg_price_point_append_only BEFORE UPDATE OR DELETE ON price_point FOR EACH ROW EXECUTE FUNCTION append_only();

-- Allergen codes a product carries: its own tags, its ingredient's tags, component ingredients, and parent allergens.
CREATE OR REPLACE FUNCTION product_allergen_codes(p_product uuid) RETURNS SETOF text LANGUAGE sql STABLE AS $$
  WITH RECURSIVE ing(id) AS (
      SELECT ingredient_id FROM product WHERE id = p_product AND ingredient_id IS NOT NULL
      UNION SELECT ic.component_id FROM ingredient_component ic JOIN ing ON ic.ingredient_id = ing.id
  ), codes(code) AS (
      SELECT allergen_code FROM product_allergen WHERE product_id = p_product
      UNION SELECT ia.allergen_code FROM ingredient_allergen ia JOIN ing ON ia.ingredient_id = ing.id
  ), up(code) AS (
      SELECT code FROM codes
      UNION SELECT a.parent_code FROM allergen a JOIN up ON a.code = up.code WHERE a.parent_code IS NOT NULL
  )
  SELECT code FROM up
$$;

-- Safety net under the AllergenGuard service (T-13). The service is the main check; this trigger makes a missed path fail loudly.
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

-- ===== 0011 Drop 2: enums and slips (written after Drop 1 ships) =====
CREATE TYPE budget_section_kind AS ENUM ('income', 'fixed', 'variable', 'buffer', 'savings');
CREATE TYPE budget_source AS ENUM ('template', 'upload');
CREATE TYPE budget_status AS ENUM ('draft', 'active', 'archived');
CREATE TYPE change_scope AS ENUM ('this_month', 'from_this_month');
CREATE TYPE receipt_status AS ENUM ('uploaded', 'extracting', 'review', 'confirmed', 'rejected', 'failed');
CREATE TYPE sum_check AS ENUM ('ok', 'mismatch', 'no_total');
CREATE TABLE receipt (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  store text,
  purchased_at timestamptz,
  total_cents bigint,
  vat_cents bigint,
  file_keys text[] NOT NULL DEFAULT '{}',
  sha256 text NOT NULL,
  status receipt_status NOT NULL DEFAULT 'uploaded',
  sum_check sum_check,
  scanned_by uuid NOT NULL,
  extraction_model text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_receipt_updated_at BEFORE UPDATE ON receipt FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE receipt_line (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  receipt_id uuid NOT NULL,
  line_no smallint NOT NULL,
  raw_text text NOT NULL,
  product_id uuid,
  match_method match_method NOT NULL,
  qty numeric(12,3) NOT NULL,
  unit_price_cents bigint NOT NULL,
  line_total_cents bigint NOT NULL,
  discount_cents bigint NOT NULL DEFAULT 0,
  budget_category_id uuid,
  add_to_pantry boolean NOT NULL DEFAULT true,
  confidence numeric(3,2) NOT NULL,
  needs_review boolean NOT NULL DEFAULT false,
  reconciled_list_item_id uuid,
  stock_movement_id bigint,
  PRIMARY KEY (id),
  CONSTRAINT receipt_line_no_double_count CHECK (NOT (reconciled_list_item_id IS NOT NULL AND stock_movement_id IS NOT NULL)),
  CONSTRAINT receipt_line_confidence CHECK (confidence BETWEEN 0 AND 1)
);

ALTER TABLE receipt_line ADD CONSTRAINT fk_receipt_line_receipt_id FOREIGN KEY (receipt_id) REFERENCES receipt (id);
ALTER TABLE receipt_line ADD CONSTRAINT fk_receipt_line_product_id FOREIGN KEY (product_id) REFERENCES product (id);
ALTER TABLE receipt_line ADD CONSTRAINT fk_receipt_line_reconciled_list_item_id FOREIGN KEY (reconciled_list_item_id) REFERENCES list_item (id);
ALTER TABLE receipt ADD CONSTRAINT fk_receipt_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE receipt ADD CONSTRAINT fk_receipt_scanned_by FOREIGN KEY (household_id, scanned_by) REFERENCES member (household_id, id);

CREATE INDEX ix_receipt_1 ON receipt (scanned_by);
CREATE UNIQUE INDEX ix_receipt_2 ON receipt (household_id, sha256);
CREATE INDEX ix_receipt_line_1 ON receipt_line (product_id);
CREATE INDEX ix_receipt_line_2 ON receipt_line (budget_category_id);
CREATE UNIQUE INDEX ix_receipt_line_3 ON receipt_line (receipt_id, line_no);
CREATE UNIQUE INDEX ix_receipt_line_4 ON receipt_line (reconciled_list_item_id) WHERE reconciled_list_item_id IS NOT NULL;

ALTER TABLE price_point ADD CONSTRAINT fk_price_point_receipt_line FOREIGN KEY (receipt_line_id) REFERENCES receipt_line (id);

-- ===== 0012 Drop 2: budget =====
CREATE TABLE budget (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  name text NOT NULL,
  source budget_source NOT NULL,
  status budget_status NOT NULL DEFAULT 'draft',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_budget_updated_at BEFORE UPDATE ON budget FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE budget_section (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  budget_id uuid NOT NULL,
  label text NOT NULL,
  kind budget_section_kind NOT NULL,
  sort smallint NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id)
);
CREATE TRIGGER trg_budget_section_updated_at BEFORE UPDATE ON budget_section FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE budget_category (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  section_id uuid NOT NULL,
  label text NOT NULL,
  internal_type text,
  earner_member_id uuid,
  sort smallint NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  archived_at timestamptz,
  archived_by uuid,
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_budget_category_updated_at BEFORE UPDATE ON budget_category FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE budget_allocation (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  category_id uuid NOT NULL,
  month date NOT NULL,
  amount_cents bigint NOT NULL,
  set_by uuid NOT NULL,
  change_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id),
  CONSTRAINT allocation_month CHECK (extract(day FROM month) = 1),
  CONSTRAINT allocation_nonneg CHECK (amount_cents >= 0)
);
CREATE TRIGGER trg_budget_allocation_updated_at BEFORE UPDATE ON budget_allocation FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TABLE budget_change (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  household_id uuid NOT NULL,
  budget_id uuid NOT NULL,
  proposed_by uuid NOT NULL,
  via audit_via NOT NULL,
  ai_action_id uuid,
  before_json jsonb NOT NULL,
  after_json jsonb NOT NULL,
  scope change_scope NOT NULL,
  confirmed_by uuid,
  applied_at timestamptz,
  undoes_change_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  UNIQUE (household_id, id)
);
CREATE TRIGGER trg_budget_change_updated_at BEFORE UPDATE ON budget_change FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE budget_category ADD CONSTRAINT fk_budget_category_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE budget_category ADD CONSTRAINT fk_budget_category_section_id FOREIGN KEY (section_id) REFERENCES budget_section (id);
ALTER TABLE budget_category ADD CONSTRAINT fk_budget_category_earner_member_id FOREIGN KEY (household_id, earner_member_id) REFERENCES member (household_id, id);
ALTER TABLE budget_category ADD CONSTRAINT fk_budget_category_archived_by FOREIGN KEY (household_id, archived_by) REFERENCES member (household_id, id);
ALTER TABLE budget_change ADD CONSTRAINT fk_budget_change_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE budget_change ADD CONSTRAINT fk_budget_change_budget_id FOREIGN KEY (household_id, budget_id) REFERENCES budget (household_id, id);
ALTER TABLE budget_change ADD CONSTRAINT fk_budget_change_proposed_by FOREIGN KEY (household_id, proposed_by) REFERENCES member (household_id, id);
ALTER TABLE budget_change ADD CONSTRAINT fk_budget_change_ai_action_id FOREIGN KEY (household_id, ai_action_id) REFERENCES ai_action (household_id, id);
ALTER TABLE budget_change ADD CONSTRAINT fk_budget_change_confirmed_by FOREIGN KEY (household_id, confirmed_by) REFERENCES member (household_id, id);
ALTER TABLE budget_change ADD CONSTRAINT fk_budget_change_undoes_change_id FOREIGN KEY (household_id, undoes_change_id) REFERENCES budget_change (household_id, id);
ALTER TABLE receipt_line ADD CONSTRAINT fk_receipt_line_budget_category_id FOREIGN KEY (budget_category_id) REFERENCES budget_category (id);
ALTER TABLE budget_section ADD CONSTRAINT fk_budget_section_budget_id FOREIGN KEY (budget_id) REFERENCES budget (id);
ALTER TABLE budget_section ADD CONSTRAINT fk_budget_section_archived_by FOREIGN KEY (archived_by) REFERENCES member (id);
ALTER TABLE budget_allocation ADD CONSTRAINT fk_budget_allocation_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE budget_allocation ADD CONSTRAINT fk_budget_allocation_category_id FOREIGN KEY (household_id, category_id) REFERENCES budget_category (household_id, id);
ALTER TABLE budget_allocation ADD CONSTRAINT fk_budget_allocation_set_by FOREIGN KEY (household_id, set_by) REFERENCES member (household_id, id);
ALTER TABLE budget_allocation ADD CONSTRAINT fk_budget_allocation_change_id FOREIGN KEY (household_id, change_id) REFERENCES budget_change (household_id, id);
ALTER TABLE budget ADD CONSTRAINT fk_budget_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE budget ADD CONSTRAINT fk_budget_archived_by FOREIGN KEY (household_id, archived_by) REFERENCES member (household_id, id);

CREATE UNIQUE INDEX ix_budget_1 ON budget (household_id) WHERE status = 'active';
CREATE INDEX ix_budget_section_1 ON budget_section (budget_id);
CREATE INDEX ix_budget_category_1 ON budget_category (household_id);
CREATE INDEX ix_budget_category_2 ON budget_category (section_id);
CREATE INDEX ix_budget_category_3 ON budget_category (earner_member_id);
CREATE INDEX ix_budget_allocation_1 ON budget_allocation (household_id);
CREATE INDEX ix_budget_allocation_2 ON budget_allocation (set_by);
CREATE INDEX ix_budget_allocation_3 ON budget_allocation (change_id);
CREATE UNIQUE INDEX ix_budget_allocation_4 ON budget_allocation (category_id, month);
CREATE INDEX ix_budget_change_1 ON budget_change (household_id);
CREATE INDEX ix_budget_change_2 ON budget_change (budget_id);
CREATE INDEX ix_budget_change_3 ON budget_change (proposed_by);
CREATE INDEX ix_budget_change_4 ON budget_change (ai_action_id);
CREATE INDEX ix_budget_change_5 ON budget_change (confirmed_by);
CREATE INDEX ix_budget_change_6 ON budget_change (undoes_change_id);

-- At the Drop 2 release only (AH-050): UPDATE feature SET available = true WHERE code IN ('slips', 'budget');

-- ===== Grants (applied by the deploy role) =====
-- The API connects as arvi_home_api. It has no UPDATE or DELETE on append-only tables, and no DELETE anywhere
-- except through the POPIA erase function run by a separate role.
-- REVOKE UPDATE, DELETE ON stock_movement, audit_log, blocked_item, price_point FROM arvi_home_api;
-- REVOKE DELETE ON ALL TABLES IN SCHEMA public FROM arvi_home_api;
-- The erase role arvi_home_erase runs erase_household(uuid) / erase_member(uuid) (Go service, AH-040) with
--   SET LOCAL arvi.erase = 'on'; inside one transaction. Only that role may set it (checked in review; the API never does).
