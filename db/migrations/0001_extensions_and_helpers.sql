-- Arvi Home migration 0001: extensions and helpers
-- Source: docs/planning/03-data-model/schema.sql (proposed v1.0) and
-- docs/planning/03-data-model/14-migration-order.md.
-- Forward-only. The Down section is intentionally empty.

-- +goose Up
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS vector;

-- +goose StatementBegin
CREATE OR REPLACE FUNCTION set_updated_at() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at := now(); RETURN NEW; END $$;
-- +goose StatementEnd

-- +goose StatementBegin
CREATE OR REPLACE FUNCTION append_only() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  -- The POPIA erase flow (AH-040) runs as arvi_home_erase and sets arvi.erase = 'on' for its transaction only.
  IF TG_OP = 'DELETE' AND current_setting('arvi.erase', true) = 'on' THEN RETURN OLD; END IF;
  RAISE EXCEPTION 'append_only: % is append-only', TG_TABLE_NAME USING ERRCODE = 'P0001';
END $$;
-- +goose StatementEnd

-- +goose Down
-- Forward-only.
