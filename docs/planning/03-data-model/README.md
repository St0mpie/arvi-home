# Data model: Arvi Home Phase 1 (v1.0)

Status: **v1.0, 26 Nov 2026**, same content as `Arvi-Home-Data-Model-v1.0.docx` (both generated from one source, so they always match). Proposed schema: `schema.sql`, which needs Jeandre's OK before any schema change is pushed.

## Files in this folder

| File | Covers |
| --- | --- |
| `README.md` | How to read, overview, tenancy and permissions |
| `01-core-household-access.md` | Core: households, members, roles, permissions and feature flags |
| `02-chat-memory-ai.md` | Chat, memory and AI actions |
| `03-food-reference-diet-allergens.md` | Food reference, diet rules and allergens |
| `04-recipes-meal-plans.md` | Recipes and meal plans |
| `05-pantry-stock.md` | Pantry and stock |
| `06-shopping-lists.md` | Shopping lists and prices |
| `07-slips-prices.md` | Slips (Drop 2) |
| `08-budget.md` | Budget (Drop 2) |
| `09-enums.md` | Every enum and where it is used |
| `10-relationships.md` | Every foreign key |
| `11-indexes-constraints.md` | Indexes, checks, triggers, the allergen safety net |
| `12-audit-retention.md` | Audit log, retention and deletion (POPIA) |
| `13-seed-reference.md` | Seed and reference data |
| `14-migration-order.md` | Migration order |
| `00-full-er-diagram.md` | Full diagram |
| `schema.sql` | Proposed schema (needs Jeandre's OK) |
| `diagrams/` | Mermaid sources and rendered PNGs |

## 1. How to read this document

### 1.1 Purpose

This is the data model for **Arvi Home Phase 1** (Drop 1 and Drop 2), version 1.0. It describes all 53 tables and 566 fields, 52 enums, 154 relationships, 150 indexes, 28 check constraints and 5 triggers. It is the companion to **Scope v1.0**; requirement IDs such as AH-DIET-06 refer to that document.

The proposed schema is in `03-data-model/schema.sql`, generated from the same source as this document. **It is proposed and needs Jeandre's OK before any schema change is pushed or any migration is applied.** The stack (Postgres 16 with pgvector) is proposed, pending Project Tech Planner review.

Claude: build migrations from this document module by module, in the task order in `06-tasks/`. Do not create tables for Phase 2 or 3 features (calendar, chores, kids' app, expenses, goals, documents). Drop 2 tables (slips and budget) are written after Drop 1 ships.

### 1.2 Marker key

| Marker | Meaning |
| --- | --- |
| [PI] | Personal information under POPIA |
| [SPI] | Special personal information under POPIA (health: allergies, diet profiles). Needs recorded consent (purpose health_data) |
| [Child] | Children's personal information. Kids are a first name, portion factor, avatar colour and food rules only (D-009) |
| [ENC] | Encrypted at rest beyond disk encryption (shelf and slip photos in S3 with SSE-KMS) |
| [APPEND] | Append-only table: rows are never updated or deleted, except deletion by the POPIA erase flow |
| [D2] | Drop 2 table or enum (slips and budget), created by the Drop 2 migrations |
| [J?] | Proposed value that needs Jeandre's OK |
| PK, FK x, UQ | Primary key, foreign key to table x, unique |

### 1.3 Field tables

Every table is shown with six columns: **Field**, **Type** (Postgres type or enum name), **Null** (yes if the field may be empty), **Default**, **Key** (PK, FK, UQ) and **Notes**. Standard columns are included in every table where they apply: `created_at` and `updated_at` (set by the database and a trigger), and for editable household-owned rows `archived_at` and `archived_by` (soft delete).

### 1.4 Conventions

- **Postgres 16 with pgvector**, `pgx` and `sqlc`; migrations with `goose`, forward-only. [TP]
- **IDs:** UUID (v7 preferred, generated in Go; the database default is `gen_random_uuid()`), except append-only ledgers, which use `bigint` identity.
- **Household isolation:** every household-owned row carries `household_id`; every query goes through `Store.Household(householdID)`; links between household rows use composite foreign keys `(household_id, x_id)` so they can never cross households. Row-level security as a second layer is open (T-07).
- **Minimal personal data (D-012):** `app_user` holds a name and an email or phone. Kids are `member` rows with a name and food rules only: no login, email, phone, date of birth, age or photo.
- **No hard deletes** in application code except the POPIA erase flow (AH-040).
- **Projections:** `pantry_item.qty_on_hand` is rebuilt from `stock_movement`; a property test proves it always matches.
- **Money:** integer cents (`bigint`), ZAR only. **Quantities:** `numeric(12,3)` plus a `unit` enum; conversions in Go.
- **Times:** UTC in the database (`timestamptz`), shown in Africa/Johannesburg. Dates shown as 26 Nov 2026.
- **Enums:** Postgres enum types; adding a value is a migration.

## 2. Overview

Eight areas. Each area has its own section with a diagram and every table in full. The full diagram is in the appendix.

| Area | Drop | Tables | Which |
| --- | --- | --- | --- |
| Core: households, members, roles, permissions and feature flags | Drop 1 | 10 | app_user, household, member, invite, feature, household_feature, role_default_permission, member_permission, consent_record, audit_log |
| Chat, memory and AI actions | Drop 1 | 8 | conversation, message, memory_fact, ai_action, ai_usage_daily, device, notification, reminder_schedule |
| Food reference, diet rules and allergens | Drop 1 | 9 | allergen, ingredient, ingredient_component, ingredient_allergen, product, product_allergen, product_alias, diet_rule, diet_profile |
| Recipes and meal plans | Drop 1 | 6 | recipe, recipe_ingredient, meal_plan_settings, meal_plan, meal_slot, meal_slot_member |
| Pantry and stock | Drop 1 | 8 | pantry_item, stock_movement, stock_check, stock_check_line, pantry_settings, stock_photo_session, stock_photo, stock_photo_item |
| Shopping lists and prices | Drop 1 | 5 | shopping_list, list_item, list_check_item, blocked_item, price_point |
| Slips (Drop 2) | Drop 2 | 2 | receipt, receipt_line |
| Budget (Drop 2) | Drop 2 | 5 | budget, budget_section, budget_category, budget_allocation, budget_change |
| Total |  | 53 | 46 in Drop 1, 7 in Drop 2 |

![How the areas feed each other.](diagrams/modules.png)

*How the areas feed each other.* Source: `diagrams/modules.mmd`

Append-only tables: `stock_movement`, `audit_log`, `blocked_item`, `price_point`. `consent_record` allows only `withdrawn_at` to be set, once.

## 3. Tenancy and permissions

### 3.1 Household isolation

A household is the unit of isolation. No query, AI tool, notification or export can reach another household's rows.

| Class | Tables | Rule |
| --- | --- | --- |
| Not household-owned (one row per sign-in identity) | app_user | Linked to members through member.user_id |
| Household-owned (household_id required, composite keys) | household, member, invite, household_feature, consent_record, audit_log, conversation, message, memory_fact, ai_action, ai_usage_daily, notification, reminder_schedule, diet_rule, diet_profile, meal_plan_settings, meal_plan, meal_slot, pantry_item, stock_movement, stock_check, pantry_settings, stock_photo_session, stock_photo, stock_photo_item, shopping_list, list_item, blocked_item, price_point, receipt, budget, budget_category, budget_allocation, budget_change | household_id NOT NULL; UNIQUE (household_id, id); children reference (household_id, parent_id) |
| Reference (seeded, shared, read-only to households) | feature, role_default_permission, allergen | Seeded by migration; no household data |
| Household-owned through a parent row | member_permission (member), device (member), ingredient_component (ingredient), ingredient_allergen (ingredient), product_allergen (product), recipe_ingredient (recipe), meal_slot_member (meal_slot), stock_check_line (stock_check), list_check_item (shopping_list), receipt_line (receipt), budget_section (budget) | Scoped through the parent row |
| Shared catalogue row when household_id is null; household-owned otherwise | ingredient, product, product_alias, recipe | Global rows are read-only to households; household rows follow the household rule |

- Every household-owned table has `UNIQUE (household_id, id)` so children can reference `(household_id, parent_id)`. The schema test proves a row in household A cannot point at a row in household B (tested in PGlite during planning).
- The Go store layer adds `WHERE household_id = $1` to every query; a lint test fails any query in `internal/store` without it.
- Row-level security (`household_id = current_setting('arvi.household_id')`) is the proposed second layer, decided under T-07 before public launch. [TP]
- Background jobs run per household with the same store; cross-household jobs (cost report, retention sweeps) use a separate read-only or erase role.

### 3.2 Roles and levels

| Role | Signs in | Notes |
| --- | --- | --- |
| owner | Yes | manage on every enabled feature; one is the primary owner |
| adult | Yes | Role defaults below; owners override per feature |
| kid | Never in Phase 1 | Name only; level none everywhere; data managed by adults |
| helper | - | Reserved for Phase 2; rejected by the API |

Levels: `none` < `view` < `edit` < `manage`. Effective level: unavailable feature gives none; feature switched off gives none; owner gives manage; kid gives none; otherwise the member override in `member_permission`, else the role default in `role_default_permission`.

| Feature | Switchable | Owner | Adult default | Kid | Available at start |
| --- | --- | --- | --- | --- | --- |
| today | No | manage | view | none | Yes |
| chat | No | manage | edit | none | Yes |
| family | No | manage | view | none | Yes |
| meals | Yes | manage | edit | none | Yes |
| pantry | Yes | manage | edit | none | Yes |
| shopping | Yes | manage | edit | none | Yes |
| slips | Yes | manage | edit | none | No (Drop 2) |
| budget | Yes | manage | none | none | No (Drop 2) |

Data-level permission rules: memory facts are retrieved only if the member can view the fact's `feature_code`; notifications carry a `feature_code` and are filtered at send time; the audit log and the safety log (`blocked_item`) are owner-only.

