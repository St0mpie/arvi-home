# 11. Budget (Drop 2)

Ships in Drop 2. Optional and sensitive. Owners only by default; the owner can grant other adults `view` or `manage` (D-003). Totals are always calculated in code. Turning the budget off must not break meals, pantry, shopping or slips.

![Budget (Drop 2): tables and links (household links left out where every table has one).](diagrams/budget.png)

*Budget (Drop 2): tables and links (household links left out where every table has one).* Source: `diagrams/budget.mmd`

### `budget` [D2]

The household's budget (one active per household in Phase 1). **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `name` | text | no |  |  |  |
| `source` | budget_source | no |  |  | `template` (Phase 1), `upload` (Phase 3). |
| `status` | budget_status | no | draft |  | `draft`, `active`, `archived`. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- UNIQUE on (household_id) WHERE status = 'active': One active budget.

### `budget_section` [D2]

A group in the family's own layout: income, fixed debit orders, monthly variable spend, buffer, savings. **Tenancy:** Household-owned through its parent `budget`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `budget_id` | uuid | no |  | FK budget |  |
| `label` | text | no |  |  | Family's own wording kept. |
| `kind` | budget_section_kind | no |  |  | `income`, `fixed`, `variable`, `buffer`, `savings`. |
| `sort` | smallint | no |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- Foreign key indexes: budget_id.

### `budget_category` [D2]

A line in the budget. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `section_id` | uuid | no |  | FK budget_section |  |
| `label` | text | no |  |  | e.g. 'Groceries', 'Kos'. |
| `internal_type` | text | yes |  |  | Mapped meaning, e.g. `groceries`, `eating_out`, `fuel`. `groceries` links slips and the meal plan cost cap. |
| `earner_member_id` | uuid | yes |  | FK member | For per-earner columns (income, fixed debit orders). |
| `sort` | smallint | no |  |  |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- Foreign key indexes: household_id; section_id; earner_member_id.

### `budget_allocation` [D2]

Planned amount for a category in a budget month. Amounts are [PI] financial data. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `category_id` | uuid | no |  | FK budget_category |  |
| `month` | date | no |  |  | First day of the budget month (aligned to budget_month_start_day). |
| `amount_cents` | bigint | no |  |  | [PI] Never negative except income adjustments (CHECK). |
| `set_by` | uuid | no |  | FK member |  |
| `change_id` | uuid | yes |  | FK budget_change |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (category_id, month): One allocation per category per month.
- Foreign key indexes: household_id; set_by; change_id.
- Check `allocation_month`: `extract(day FROM month) = 1`. First day of the month.
- Check `allocation_nonneg`: `amount_cents >= 0`. No negative allocations.

### `budget_change` [D2]

Every change, proposed by chat or UI, with before and after. Undo writes a reversing change. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `budget_id` | uuid | no |  | FK budget |  |
| `proposed_by` | uuid | no |  | FK member |  |
| `via` | audit_via | no |  |  |  |
| `ai_action_id` | uuid | yes |  | FK ai_action |  |
| `before_json` | jsonb | no |  |  |  |
| `after_json` | jsonb | no |  |  |  |
| `scope` | change_scope | no |  |  | `this_month`, `from_this_month`. |
| `confirmed_by` | uuid | yes |  | FK member | Must hold budget `manage`. |
| `applied_at` | timestamptz | yes |  |  |  |
| `undoes_change_id` | uuid | yes |  | FK budget_change |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- Foreign key indexes: household_id; budget_id; proposed_by; ai_action_id; confirmed_by; undoes_change_id.


