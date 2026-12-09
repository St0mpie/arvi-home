# 4. Core: households, members, roles, permissions and feature flags

Who is in the household (adults who sign in, and kids added by name only), what each person may see and do, and which sections the household has switched on. Every other module reads from here. Permissions are resolved server-side on every request and every AI tool call (see 04-api and 05-ai).

![Core: households, members, roles, permissions and feature flags: tables and links (household links left out where every table has one).](diagrams/core.png)

*Core: households, members, roles, permissions and feature flags: tables and links (household links left out where every table has one).* Source: `diagrams/core.mmd`

### `app_user`

An adult who can sign in. Kids never get an app_user in Phase 1 (D-009). Minimal data: name, and email or phone for login. **Tenancy:** Not household-owned (one row per sign-in identity).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `auth_subject` | text | no |  | UQ | Subject from Logto (shared sign-in for all Arvi products, D-013). |
| `email` | citext | yes |  | UQ | [PI] Email or phone is needed to sign in: CHECK (email is not null or phone is not null). Nothing else is collected (D-012). |
| `phone` | text | yes |  | UQ | [PI] E.164. |
| `display_name` | text | no |  |  | [PI] Name. |
| `locale` | text | no | en-ZA |  | Default `en-ZA`. |
| `last_login_at` | timestamptz | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (auth_subject): From the field definition.
- UNIQUE on (email): From the field definition.
- UNIQUE on (phone): From the field definition.
- Check `app_user_contact`: `email IS NOT NULL OR phone IS NOT NULL`. Sign-in needs an email or a phone (D-012).

### `household`

One home. The unit of data isolation: every household-owned row carries household_id. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `name` | text | no |  |  | e.g. 'The Smith family'. |
| `timezone` | text | no | Africa/Johannesburg |  | Default `Africa/Johannesburg`. |
| `currency` | char(3) | no | ZAR |  | `ZAR` only in Phase 1. |
| `budget_month_start_day` | smallint | no | 25 |  | Payday, 1 to 31. Default 25. Drives the budget month. |
| `plan` | household_plan | no | beta |  | `beta`, `free`, `family`, `family_plus`. Beta households are `beta` in Phase 1. |
| `primary_owner_member_id` | uuid | yes |  | FK member | The main member. Exactly one. Set when the household is created (nullable only during creation). |
| `privacy_notice_version` | text | no |  |  | Version accepted by the primary owner at creation. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- Foreign key indexes: primary_owner_member_id.
- Check `household_payday`: `budget_month_start_day BETWEEN 1 AND 31`. Payday range.
- Check `household_currency`: `currency = 'ZAR'`. Rands only in Phase 1.

### `member`

A person in the household. May or may not have a login. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `user_id` | uuid | yes |  | FK app_user | Always null for kids (CHECK: role = kid implies user_id is null). Null for adults not yet invited. Unique per household. |
| `display_name` | text | no |  |  | [PI] [Child] for kids: a first name or nickname is the only thing stored (D-009). |
| `role` | member_role | no |  |  | `owner`, `adult`, `kid`. `helper` is reserved for later (enum value exists, API rejects it in Phase 1). Kid rows have no login, invite, email or phone. |
| `is_primary_owner` | boolean | no | false |  | True for exactly one member per household (partial unique index). The primary owner can never be demoted or removed while they are primary. |
| `eats_at_home` | boolean | no | true |  | Default true. False means the meal planner ignores this member (e.g. a lodger). |
| `default_portion_factor` | numeric(4,2) | no | 1.00 |  | Default 1.00 for adults, 0.60 for kids; an adult can change it per member. Used by the plan and list builder. No age or date of birth is stored. |
| `avatar_colour` | text | no |  |  | Hex from the design tokens. |
| `status` | member_status | no | active |  | `active`, `invited` (adults only), `left`. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- UNIQUE on (household_id) WHERE is_primary_owner: Exactly one primary owner per household.
- UNIQUE on (household_id, user_id) WHERE user_id IS NOT NULL: A login joins a household once.
- Foreign key indexes: user_id.
- Check `member_kid_no_login`: `role <> 'kid' OR user_id IS NULL`. Kids never have a login (D-009).
- Check `member_portion`: `default_portion_factor > 0 AND default_portion_factor <= 3`. Sane portion factor.
- Check `member_primary_is_owner`: `NOT is_primary_owner OR role = 'owner'`. The primary owner is an owner.

### `invite`

A pending invitation for an adult to join and link a login to a member row. Never created for kids. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `member_id` | uuid | no |  | FK member | The adult member row the invitee will claim. Service rejects kid rows. |
| `invited_by` | uuid | no |  | FK member | Must have `family:manage`. |
| `token_hash` | bytea | no |  |  | SHA-256 of the one-time token. The token itself is never stored. |
| `sent_to` | text | yes |  |  | [PI] email, if sent by email. Link and QR invites leave this empty. |
| `expires_at` | timestamptz | no | now() + interval '7 days' |  | Default 7 days. |
| `accepted_at` | timestamptz | yes |  |  |  |
| `revoked_at` | timestamptz | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (token_hash): Token lookup.
- Foreign key indexes: household_id; member_id; invited_by.

### `feature`

Reference list of switchable sections (seeded, not household-owned). **Tenancy:** Reference (seeded, shared, read-only to households).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `code` | text | no |  | PK | `today`, `chat`, `family`, `meals`, `pantry`, `shopping`, `slips`, `budget`. Later: `expenses`, `goals`, `documents`, `calendar`, `chores`, `kids_app`. |
| `name` | text | no |  |  | Display name. |
| `phase` | smallint | no |  |  | 1, 2 or 3. Only phase 1 features can be enabled in Phase 1. |
| `drop` | smallint | yes |  |  | Phase 1 only: 1 (meals, pantry, shopping) or 2 (slips, budget). |
| `can_disable` | boolean | no |  |  | False for `today`, `chat`, `family` (core is always on). |
| `default_enabled` | boolean | no |  |  | True for all phase 1 features except none; budget defaults on but owner-only. |
| `sensitive` | boolean | no |  |  | True for `budget` (and later `expenses`, `goals`, `documents`). Sensitive features default to owners only. |
| `available` | boolean | no | true |  | False until the drop that ships it. `slips` and `budget` are seeded unavailable until Drop 2 and hidden from everyone while false. |
| `depends_on` | text[] | no | '{}' |  | Hard dependencies only, e.g. none in Phase 1. Soft links are handled in code (budget off means no cost cap). |

### `household_feature`

Which sections this household has switched on. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `household_id` | uuid | no |  | PK, FK household | PK part 1. |
| `feature_code` | text | no |  | PK, FK feature | PK part 2. |
| `enabled` | boolean | no | true |  |  |
| `changed_by` | uuid | no |  | FK member | Owner only. |
| `changed_at` | timestamptz | no | now() |  |  |

- Primary key: (household_id, feature_code).
- Foreign key indexes: feature_code; changed_by.

### `role_default_permission`

Seeded defaults: the level each role gets for each feature unless the owner overrides it. **Tenancy:** Reference (seeded, shared, read-only to households).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `role` | member_role | no |  | PK | PK part 1. |
| `feature_code` | text | no |  | PK, FK feature | PK part 2. |
| `level` | permission_level | no |  |  | `none`, `view`, `edit`, `manage`. Ordered: manage > edit > view > none. |

- Primary key: (role, feature_code).
- Foreign key indexes: feature_code.

### `member_permission`

Owner overrides per member and feature. Absent row means the role default applies. **Tenancy:** Household-owned through its parent `member`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `member_id` | uuid | no |  | PK, FK member | PK part 1. |
| `feature_code` | text | no |  | PK, FK feature | PK part 2. |
| `level` | permission_level | no |  |  |  |
| `granted_by` | uuid | no |  | FK member | Must be an owner. |
| `granted_at` | timestamptz | no | now() |  |  |

- Primary key: (member_id, feature_code).
- Foreign key indexes: feature_code; granted_by.

### `consent_record`

POPIA consent. Append-only. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `subject_member_id` | uuid | no |  | FK member | Whose data the consent covers. [Child] for kids. |
| `given_by_member_id` | uuid | no |  | FK member | For kids and for health data of others: an owner or adult acting as competent person. |
| `purpose` | consent_purpose | no |  |  | `privacy_notice`, `health_data` (allergies, diet rules), `child_data` (a kid's name and food rules), `voice_processing`, `images` (shelf photos, and slip photos in Drop 2). |
| `notice_version` | text | no |  |  |  |
| `given_at` | timestamptz | no | now() |  |  |
| `withdrawn_at` | timestamptz | yes |  |  | Withdrawing `health_data` disables allergy rules for that member with a clear warning. |

- Index on (household_id, subject_member_id, purpose) WHERE withdrawn_at IS NULL: Current consents.
- Foreign key indexes: subject_member_id; given_by_member_id.

### `audit_log` [APPEND]

Append-only record of every change to permissions, flags, diet rules, budget and anything the AI applied. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | bigint | no | identity | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `actor_member_id` | uuid | yes |  | FK member | Null for system jobs. |
| `via` | audit_via | no |  |  | `ui`, `ai`, `system`. |
| `action` | text | no |  |  | e.g. `permission.set`, `diet_rule.create`, `list_item.blocked`. |
| `entity` | text | no |  |  | Table name. |
| `entity_id` | uuid | yes |  |  |  |
| `before_json` | jsonb | yes |  |  | Never contains budget amounts for members without budget access (the log is owner-only anyway). |
| `after_json` | jsonb | yes |  |  | Never contains budget amounts for members without budget access (the log is owner-only anyway). |
| `at` | timestamptz | no | now() |  |  |

- Index on (household_id, at DESC): Household history.
- Foreign key indexes: actor_member_id.


