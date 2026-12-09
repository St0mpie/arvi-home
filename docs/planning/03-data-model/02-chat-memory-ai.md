# 5. Chat, memory and AI actions

One chat per member, a shared household memory, and proposals the AI makes that wait for a person to confirm. Memory facts carry the feature they belong to, so retrieval can filter out anything the asking member may not see.

![Chat, memory and AI actions: tables and links (household links left out where every table has one).](diagrams/chat.png)

*Chat, memory and AI actions: tables and links (household links left out where every table has one).* Source: `diagrams/chat.mmd`

### `conversation`

A chat thread. Phase 1: one main thread per member plus optional topic threads. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `member_id` | uuid | no |  | FK member | Owner of the thread. Threads are private to the member. |
| `title` | text | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- Foreign key indexes: household_id; member_id.

### `message`

One turn in a conversation. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `conversation_id` | uuid | no |  | FK conversation |  |
| `author` | message_author | no |  |  | `member`, `assistant`, `tool`. |
| `member_id` | uuid | yes |  | FK member | Set when author is member. |
| `channel` | message_channel | no | text |  | `text`, `voice`, `photo`. |
| `text` | text | no |  |  | [PI] Transcribed text for voice. Raw audio is never stored. |
| `cards_json` | jsonb | yes |  |  | Inline cards rendered by the app (list, plan, budget line, confirm card). |
| `tool_calls_json` | jsonb | yes |  |  | Tool calls and results for this turn, for debugging. Redacted of features the member cannot see. |
| `tokens_in` | int | no | 0 |  | For cost tracking. |
| `tokens_out` | int | no | 0 |  | For cost tracking. |
| `created_at` | timestamptz | no | now() |  |  |

- Index on (conversation_id, created_at): Conversation history.
- Foreign key indexes: household_id; member_id.

### `memory_fact`

A structured fact the household told Arvi, usable by any member allowed to see its feature. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `feature_code` | text | no |  | FK feature | Retrieval is filtered by the asking member's permission on this feature. |
| `subject_member_id` | uuid | yes |  | FK member | Who the fact is about, if anyone. |
| `kind` | text | no |  |  | e.g. `preference`, `routine`, `store_preference`, `note`. Diet rules and allergies are NOT memory facts: they live in diet_rule. |
| `text` | text | no |  |  | Plain sentence, e.g. 'We shop at Checkers Sixty60 on Saturdays'. |
| `value_json` | jsonb | yes |  |  |  |
| `source_message_id` | uuid | yes |  | FK message |  |
| `confirmed_by` | uuid | yes |  | FK member |  |
| `embedding` | vector(1536) | no |  |  | pgvector. Dimension depends on the embedding model (open tech decision). |
| `superseded_by` | uuid | yes |  | FK memory_fact | Newer fact replaces older; old one kept for history. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- HNSW on (embedding vector_cosine_ops): Similarity search (pgvector).
- Index on (household_id, feature_code) WHERE superseded_by IS NULL: Current facts per feature, filtered by permission.
- Foreign key indexes: feature_code; subject_member_id; source_message_id; confirmed_by; superseded_by.

### `ai_action`

A change the AI proposes. Nothing is applied until a member with the right permission confirms. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `conversation_id` | uuid | no |  | FK conversation |  |
| `proposed_for_member_id` | uuid | no |  | FK member | The member who asked. |
| `tool` | text | no |  |  | Tool name, e.g. `budget.move_allocation`. |
| `feature_code` | text | no |  | FK feature | Permission is re-checked at confirm time. |
| `args_json` | jsonb | no |  |  | Validated arguments. |
| `preview_json` | jsonb | no |  |  | Before and after shown on the confirm card. |
| `status` | ai_action_status | no | proposed |  | `proposed`, `confirmed`, `rejected`, `expired`, `applied`, `failed`. |
| `decided_by` | uuid | yes |  | FK member |  |
| `decided_at` | timestamptz | yes |  |  |  |
| `expires_at` | timestamptz | no | now() + interval '24 hours' |  | Default 24 hours. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Index on (household_id, status) WHERE status = 'proposed': Pending confirm cards.
- Foreign key indexes: conversation_id; proposed_for_member_id; feature_code; decided_by.

### `ai_usage_daily`

Metering for cost guardrails. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `household_id` | uuid | no |  | PK, FK household | PK part 1. |
| `day` | date | no |  | PK | PK part 2. |
| `model` | text | no |  | PK | PK part 3. |
| `calls` | int | no | 0 |  |  |
| `tokens_in` | bigint | no | 0 |  |  |
| `tokens_out` | bigint | no | 0 |  |  |
| `audio_seconds` | int | no | 0 |  | Server-side speech only, if used. |
| `cost_microcents` | bigint | no | 0 |  | Estimated cost in millionths of a cent to avoid rounding; rolled up for reports. |

- Primary key: (household_id, day, model).

### `device`

A signed-in device, for push notifications. **Tenancy:** Household-owned through its parent `member`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `member_id` | uuid | no |  | FK member |  |
| `platform` | device_platform | no |  |  | `ios`, `android`, `web`. |
| `push_token` | text | yes |  |  | [PI] Rotated on refresh. |
| `last_seen_at` | timestamptz | no | now() |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (push_token) WHERE push_token IS NOT NULL: Push token once.
- Foreign key indexes: member_id.

### `notification`

Anything Arvi sends to a member (push or in-app). **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `member_id` | uuid | no |  | FK member |  |
| `kind` | text | no |  |  | e.g. `weekly_shop`, `stock_check_due`, `allergen_block`, `budget_nudge`. |
| `feature_code` | text | no |  | FK feature | Not sent if the member has no view on it at send time. |
| `title` | text | no |  |  | Never contains budget amounts in the push body (lock-screen privacy); amounts show in-app only. |
| `body` | text | no |  |  | Never contains budget amounts in the push body (lock-screen privacy); amounts show in-app only. |
| `sent_at` | timestamptz | yes |  |  |  |
| `read_at` | timestamptz | yes |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Index on (member_id, created_at DESC) WHERE read_at IS NULL: Unread inbox.
- Foreign key indexes: household_id; feature_code.

### `reminder_schedule`

Recurring jobs: weekly shop reminder, monthly stock check, month-end budget review. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `kind` | reminder_kind | no |  |  | `weekly_shop`, `monthly_stock_check`, `month_end_budget`. |
| `rrule` | text | no |  |  | RFC 5545, e.g. `FREQ=WEEKLY;BYDAY=FR;BYHOUR=18`. |
| `recipient_member_ids` | uuid[] | no | '{}' |  | Filtered by permission at send time. |
| `next_run_at` | timestamptz | no |  |  |  |
| `enabled` | boolean | no | true |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Index on (next_run_at) WHERE enabled: Scheduler scan.
- Foreign key indexes: household_id.


