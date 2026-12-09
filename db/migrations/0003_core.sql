-- +goose NO TRANSACTION
-- +goose Up
-- Arvi Home migration 0003: core household, access and audit log.
-- Source: docs/planning/03-data-model/schema.sql (proposed v1.0) and
-- docs/planning/03-data-model/14-migration-order.md.
-- Forward-only. The Down section is intentionally empty.
-- Tables follow schema.sql section 0003. The allergen catalogue is not
-- part of this migration (it is reference data for AH-007). Seed rows
-- for feature and role_default_permission are migration 0004 (AH-005).
BEGIN;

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

ALTER TABLE role_default_permission ADD CONSTRAINT fk_role_default_permission_feature_code FOREIGN KEY (feature_code) REFERENCES feature (code);
ALTER TABLE household ADD CONSTRAINT fk_household_primary_owner_member_id FOREIGN KEY (primary_owner_member_id) REFERENCES member (id);
ALTER TABLE household ADD CONSTRAINT fk_household_archived_by FOREIGN KEY (archived_by) REFERENCES member (id);
ALTER TABLE household_feature ADD CONSTRAINT fk_household_feature_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE household_feature ADD CONSTRAINT fk_household_feature_feature_code FOREIGN KEY (feature_code) REFERENCES feature (code);
ALTER TABLE household_feature ADD CONSTRAINT fk_household_feature_changed_by FOREIGN KEY (household_id, changed_by) REFERENCES member (household_id, id);
ALTER TABLE consent_record ADD CONSTRAINT fk_consent_record_household_id FOREIGN KEY (household_id) REFERENCES household (id);
ALTER TABLE consent_record ADD CONSTRAINT fk_consent_record_subject_member_id FOREIGN KEY (household_id, subject_member_id) REFERENCES member (household_id, id);
ALTER TABLE consent_record ADD CONSTRAINT fk_consent_record_given_by_member_id FOREIGN KEY (household_id, given_by_member_id) REFERENCES member (household_id, id);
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

CREATE TRIGGER trg_audit_log_append_only BEFORE UPDATE OR DELETE ON audit_log FOR EACH ROW EXECUTE FUNCTION append_only();

-- +goose StatementBegin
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
-- +goose StatementEnd
CREATE TRIGGER trg_consent_guard BEFORE UPDATE OR DELETE ON consent_record FOR EACH ROW EXECUTE FUNCTION consent_guard();

-- +goose StatementBegin
CREATE OR REPLACE FUNCTION invite_adults_only() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF (SELECT role FROM member WHERE id = NEW.member_id) = 'kid' THEN
    RAISE EXCEPTION 'invite_adults_only: kids are added by name only (D-009)' USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END $$;
-- +goose StatementEnd
CREATE TRIGGER trg_invite_adults_only BEFORE INSERT ON invite FOR EACH ROW EXECUTE FUNCTION invite_adults_only();

COMMIT;

-- The API role is created here (AH-002). Its password is not stored in this
-- migration: boot sets it from API_DB_PASSWORD. CREATE ROLE cannot run inside
-- a transaction block, so the table DDL is committed first.
-- +goose StatementBegin
DO $role$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'arvi_home_api') THEN
    CREATE ROLE arvi_home_api LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
  END IF;
END
$role$;
-- +goose StatementEnd

GRANT USAGE ON SCHEMA public TO arvi_home_api;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO arvi_home_api;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO arvi_home_api;
-- Append-only tables: the API role cannot UPDATE or DELETE them.
-- stock_movement, blocked_item and price_point are created by later migrations;
-- those migrations must repeat this revoke when the tables exist.
REVOKE UPDATE, DELETE ON TABLE audit_log FROM arvi_home_api;

-- +goose StatementBegin
DO $connect$
BEGIN
  EXECUTE format('GRANT CONNECT ON DATABASE %I TO arvi_home_api', current_database());
END
$connect$;
-- +goose StatementEnd

-- Future tables created by the migrator role. Later migrations still revoke
-- UPDATE and DELETE on any new append-only table.
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO arvi_home_api;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO arvi_home_api;

-- +goose Down
-- Forward-only.
