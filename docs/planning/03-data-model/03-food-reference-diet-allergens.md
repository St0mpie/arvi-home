# 6. Food reference, diet rules and allergens

The safety-critical module. Ingredients form a taxonomy (mushroom covers mushroom sauce), and ingredients and products carry allergen tags with a presence of `contains` or `may_contain`. Diet rules are all strict (decision D-001). The rules engine (05-ai/rule-enforcement.md) reads only these tables, never the model's opinion.

![Food reference, diet rules and allergens: tables and links (household links left out where every table has one).](diagrams/food.png)

*Food reference, diet rules and allergens: tables and links (household links left out where every table has one).* Source: `diagrams/food.mmd`

### `allergen`

Reference list (seeded). Codes follow the SA R146 labelling list plus common EU extras. **Tenancy:** Reference (seeded, shared, read-only to households).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `code` | text | no |  | PK | `gluten`, `wheat`, `crustaceans`, `molluscs`, `eggs`, `fish`, `peanuts`, `soy`, `milk`, `tree_nuts`, `sesame`, `mustard`, `celery`, `lupin`, `sulphites`. |
| `name` | text | no |  |  |  |
| `parent_code` | text | yes |  | FK allergen | e.g. `wheat` is under `gluten`. A rule on the parent covers the children. |

- Foreign key indexes: parent_code.

### `ingredient`

Generic food, independent of brand. Global rows have household_id null; households can add their own. **Tenancy:** Shared catalogue row when household_id is null; household-owned otherwise.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | yes |  | FK household | Null for the shared catalogue. |
| `name` | text | no |  |  | Singular, lower case, e.g. `mushroom`. |
| `parent_id` | uuid | yes |  | FK ingredient | Taxonomy, e.g. `button mushroom` under `mushroom`; `mushroom sauce` links via ingredient_component. |
| `aliases` | text[] | no | '{}' |  | Afrikaans and slang names, e.g. `sampioen`. |
| `food_tags` | text[] | no | '{}' |  | Lifestyle tags, e.g. `meat`, `pork`, `animal_product`, `high_carb`. Used by lifestyle rules (halaal, vegetarian, keto). |
| `allergen_status` | allergen_status | no | unknown |  | `verified`, `ai_suggested`, `unknown`. Only `verified` counts as safe. See fail-closed rule. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(name)): One name per catalogue (global or household).
- GIN on (aliases): Synonym and Afrikaans lookup.
- Foreign key indexes: household_id; parent_id.

### `ingredient_component`

Composite ingredients: `mushroom sauce` contains `mushroom`; `pesto` contains `pine nuts`. **Tenancy:** Household-owned through its parent `ingredient`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `ingredient_id` | uuid | no |  | PK, FK ingredient | PK part 1. The composite. |
| `component_id` | uuid | no |  | PK, FK ingredient | PK part 2. Expanded recursively by the rules engine (cycle-safe). |

- Primary key: (ingredient_id, component_id).
- Foreign key indexes: component_id.

### `ingredient_allergen`

Allergens an ingredient carries. **Tenancy:** Household-owned through its parent `ingredient`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `ingredient_id` | uuid | no |  | PK, FK ingredient | PK part 1. |
| `allergen_code` | text | no |  | PK, FK allergen | PK part 2. |
| `presence` | allergen_presence | no |  |  | `contains` or `may_contain`. Both block (D-001). |
| `source` | tag_source | no |  |  | `seed`, `label`, `user`, `ai`. `ai` rows are suggestions until confirmed. |
| `confirmed_by` | uuid | yes |  | FK member |  |
| `confirmed_at` | timestamptz | yes |  |  |  |

- Primary key: (ingredient_id, allergen_code).
- Foreign key indexes: allergen_code; confirmed_by.

### `product`

Something you can buy: a brand or a generic pack. Links to the ingredient it is. **Tenancy:** Shared catalogue row when household_id is null; household-owned otherwise.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | yes |  | FK household | Null for shared catalogue. |
| `name` | text | no |  |  | e.g. `Full cream milk 2L`. |
| `brand` | text | yes |  |  |  |
| `ingredient_id` | uuid | yes |  | FK ingredient | Null for non-food (dishwasher tablets). |
| `category` | product_category | no |  |  | Aisle group (see the product_category enum). Drives list splitting and shop-mode grouping. |
| `default_unit` | unit | no |  |  | `g`, `kg`, `ml`, `l`, `each`, `pack`. |
| `pack_size` | numeric(12,3) | yes |  |  |  |
| `pack_unit` | unit | yes |  |  |  |
| `typical_weight_g` | numeric(10,2) | yes |  |  | For converting `3 potatoes` to grams. |
| `shelf_life_days` | int | yes |  |  | Fresh items under 10 days go on weekly lists. |
| `is_food` | boolean | no | true |  |  |
| `allergen_status` | allergen_status | no | unknown |  | As on ingredient. A product inherits its ingredient's allergens and adds its own (label `may contain` lines). |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(name), coalesce(brand, '')): No duplicate products.
- Foreign key indexes: household_id; ingredient_id.

### `product_allergen`

Allergens on a specific product label, including `may contain` statements. **Tenancy:** Household-owned through its parent `product`.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `product_id` | uuid | no |  | PK, FK product | PK part 1. |
| `allergen_code` | text | no |  | PK, FK allergen | PK part 2. |
| `presence` | allergen_presence | no |  |  | `contains` or `may_contain`. |
| `source` | tag_source | no |  |  |  |
| `confirmed_by` | uuid | yes |  | FK member |  |
| `confirmed_at` | timestamptz | yes |  |  |  |

- Primary key: (product_id, allergen_code).
- Foreign key indexes: allergen_code; confirmed_by.

### `product_alias`

Learnt mapping from a name seen on a shelf photo (or, in Drop 2, a slip) to a product. Saves asking twice. **Tenancy:** Shared catalogue row when household_id is null; household-owned otherwise.

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | yes |  | FK household | Null once promoted to the shared catalogue (later, with consent). |
| `source` | alias_source | no |  |  | `photo`, `slip`, `manual`. |
| `store` | text | yes |  |  | Only for slips. |
| `raw_text` | text | no |  |  | e.g. `Koo baked beans 410g` or `FF MLK 2L`. |
| `product_id` | uuid | no |  | FK product |  |
| `confirmed_by` | uuid | yes |  | FK member |  |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |

- UNIQUE on (coalesce(household_id, '00000000-0000-0000-0000-000000000000'::uuid), source, coalesce(store, ''), lower(raw_text)): Learned names (photo, slip, manual).
- Foreign key indexes: household_id; product_id; confirmed_by.

### `diet_rule`

A strict rule for one member. All rules are hard rules in Phase 1 (D-001). **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `member_id` | uuid | no |  | FK member | [SPI] for allergies (health data); [Child] for kids. |
| `kind` | diet_rule_kind | no |  |  | `allergy`, `exclude` (does not eat), `lifestyle` (halaal, kosher, vegetarian, vegan, pescatarian). |
| `target_type` | rule_target | no |  |  | `allergen`, `ingredient`, `food_tag`. |
| `allergen_code` | text | yes |  | FK allergen | When target_type = allergen. |
| `ingredient_id` | uuid | yes |  | FK ingredient | When target_type = ingredient. Covers children in the taxonomy and composites. |
| `food_tag` | text | yes |  |  | When target_type = food_tag, e.g. `pork`. |
| `severity` | allergy_severity | yes |  |  | `mild`, `severe`, `anaphylactic`. Informational only; every allergy blocks the same way. |
| `note` | text | yes |  |  |  |
| `created_by` | uuid | no |  | FK member |  |
| `source_message_id` | uuid | yes |  | FK message | When created by chat. |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- Index on (household_id, member_id) WHERE archived_at IS NULL: Active rules for the rules engine.
- Foreign key indexes: member_id; allergen_code; ingredient_id; created_by; source_message_id.
- Check `diet_rule_one_target`: `num_nonnulls(allergen_code, ingredient_id, food_tag) = 1`. Exactly one target.
- Check `diet_rule_target_matches`: `(target_type = 'allergen') = (allergen_code IS NOT NULL) AND (target_type = 'ingredient') = (ingredient_id IS NOT NULL) AND (target_type = 'food_tag') = (food_tag IS NOT NULL)`. Target column matches target_type.
- Check `diet_rule_severity`: `severity IS NULL OR kind = 'allergy'`. Severity only on allergies.

### `diet_profile`

A dated diet for one member, e.g. keto from 1 January. **Tenancy:** Household-owned (household_id required, composite keys).

| Field | Type | Null | Default | Key | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | uuid | no | gen_random_uuid() | PK |  |
| `household_id` | uuid | no |  | FK household |  |
| `member_id` | uuid | no |  | FK member | [SPI] |
| `type` | text | no |  |  | `keto`, `low_carb`, `banting`, `intermittent_fasting`, `custom`. |
| `starts_on` | date | no |  |  |  |
| `ends_on` | date | yes |  |  |  |
| `rules_json` | jsonb | no |  |  | Extra soft guidance for the planner (e.g. carbs under 50 g a day). Hard exclusions from a profile are written as diet_rule rows with the same dates. |
| `kcal_target` | int | yes |  |  | Phase 3 (calorie coaching). Never set for kids (blocked in code). |
| `created_at` | timestamptz | no | now() |  | Set by the database. UTC. |
| `updated_at` | timestamptz | no | now() |  | Set by trigger on update. UTC. |
| `archived_at` | timestamptz | yes |  |  | Soft delete. Nothing household-owned is hard-deleted except by the POPIA erase flow (AH-040). |
| `archived_by` | uuid | yes |  | FK member | Who archived it. |

- Index on (member_id, starts_on) WHERE archived_at IS NULL: Dated profiles.
- Foreign key indexes: household_id.
- Check `diet_profile_dates`: `ends_on IS NULL OR ends_on >= starts_on`. Valid date range.


