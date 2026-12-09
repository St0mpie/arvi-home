# 18. Seed and reference data

### 18.1 Seeded by migration 0004

| Table | Rows | Notes |
| --- | --- | --- |
| `feature` | 8 | today, chat, family, meals, pantry, shopping, slips, budget. slips and budget have available = false until the Drop 2 release (AH-050) |
| `role_default_permission` | 32 | 4 roles x 8 features, as in the Roles and levels table; helper gets none |
| `allergen` | 15 | Below. wheat has parent gluten |

| Code | Name | Parent |
| --- | --- | --- |
| gluten | Gluten (cereals containing gluten) | - |
| wheat | Wheat | gluten |
| crustaceans | Crustaceans | - |
| molluscs | Molluscs | - |
| eggs | Eggs | - |
| fish | Fish | - |
| peanuts | Peanuts | - |
| soy | Soy | - |
| milk | Milk | - |
| tree_nuts | Tree nuts | - |
| sesame | Sesame | - |
| mustard | Mustard | - |
| celery | Celery | - |
| lupin | Lupin | - |
| sulphites | Sulphites | - |

The list follows the South African labelling regulations (R146) common allergens plus the usual EU extras, so labels on imported products map cleanly. Final list to be reviewed with the seed (T-11).

### 18.2 Ingredient and product catalogue (migration 0005)

- Source: a hand-curated CSV of about 300 South African ingredients, reviewed by Jeandre and Monique before AH-007 (T-11, open item O-05).
- Ingredient CSV columns: code, name, parent_code, aliases (including Afrikaans: aartappels, uie, wors, boerewors, vleis), food_tags (halaal, kosher, vegetarian, vegan, pork, beef), allergens with presence, allergen_status (verified only after review).
- Composite ingredients (for example pesto: basil, pine nuts, parmesan) are seeded in `ingredient_component`.
- Product seed: generic packs only (for example "Full cream milk 2 L", "Brown sugar 2 kg"); no brand data in the seed. Household products are created by members, photos and slips and start with allergen_status unknown.
- Global rows have household_id null and are read-only to households.

### 18.3 Test and demo data

Synthetic only (never real household data): the test household "The Smith family" with owners Sarah and Mark, adult Gran, kids Liam and Mia (Mia: peanut allergy, severe; Mark: no mushrooms; one adult on keto from the 1st of next month; halaal rule optional per test). Fixtures live under `api/testdata/` and are never loaded in production.


