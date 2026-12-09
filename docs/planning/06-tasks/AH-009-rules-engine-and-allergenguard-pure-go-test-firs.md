# AH-009: Rules engine and AllergenGuard (pure Go, test-first)

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** AH-007, AH-008  
**Read first:** `05-ai/rule-enforcement.md`, `07-testing/allergen-safety-tests.md`  
**Requirements:** AH-DIET-04, AH-DIET-05, AH-DIET-06, AH-DIET-07, AH-DIET-09, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The code that makes allergy and dislike rules impossible to break.

## Scope

- Package `internal/rules`: `ExpandIngredient`, `CheckRecipe(recipe, members)`, `CheckProduct(product, household)`, `CheckFreeText`
- AllergenGuard: any `contains` or `may_contain` for any household allergy blocks; `unknown` or `ai_suggested` allergen status blocks for households with any allergy rule (fail closed); unresolved food text blocks
- Dislike (`exclude`) and lifestyle rules apply to meals for the members eating them; they do not block household shopping lists (others may eat the item) unless every eating member excludes it
- Returns structured reasons for the UI and the AI repair loop
- DB trigger on `list_item` insert requiring `allergen_checked_hash` for food items (defence in depth)

## Acceptance criteria

- [ ] 100% branch coverage on `internal/rules`
- [ ] Engine has no dependency on the AI package
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-009: Rules engine and AllergenGuard (pure Go, test-first)`, with a summary of what changed and where

## Tests to write

- See `07-testing/allergen-safety-tests.md`: all cases A-01 to A-26 and D-01 to D-05
- Property test: random recipes and rule sets, a passed recipe never contains a blocked allergen after full expansion
- Fuzz test on free-text item names

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
