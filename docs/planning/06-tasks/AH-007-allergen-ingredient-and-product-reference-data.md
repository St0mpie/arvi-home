# AH-007: Allergen, ingredient and product reference data

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** AH-002  
**Read first:** `03-data-model/03-food-reference-diet-allergens.md`  
**Requirements:** AH-DIET-03, AH-DIET-08, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The food catalogue the rules engine trusts.

## Scope

- Migrations: `allergen`, `ingredient`, `ingredient_component`, `ingredient_allergen`, `product`, `product_allergen`
- Seed allergens (SA R146 list plus extras) with parent codes
- Seed a starter ingredient taxonomy (about 300 common SA ingredients) from a reviewed CSV in `db/seed/`, with allergen tags marked `seed` and status `verified` only where reviewed
- Household-owned ingredient and product creation; AI-suggested tags stored as `ai` and status `ai_suggested`
- Product aliases (`product_alias`, source `photo`, `slip` or `manual`) so a confirmed match is remembered

## Acceptance criteria

- [ ] Composite and taxonomy expansion handles cycles
- [ ] Status `verified` can only be set by a member with `meals:manage` or by a reviewed seed
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-007: Allergen, ingredient and product reference data`, with a summary of what changed and where

## Tests to write

- Seed integrity test: every seeded allergen tag references a real allergen; no `may_contain` lost on import
- Expansion tests: `mushroom sauce` expands to `mushroom`; `pesto` to `pine nuts` (tree_nuts)

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
