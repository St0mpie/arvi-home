# AH-022: Dated diet changes ("starting keto next month")

**Drop:** 1  
**Milestone:** M3 Meals  
**Depends on:** AH-021  
**Read first:** `01-product/phase1-scope.md`  
**Requirements:** AH-DIET-12, AH-MEAL-08, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Diet profiles with start dates regenerate the affected days and lists.

## Scope

- Create `diet_profile` by chat with dates; hard exclusions written as dated `diet_rule` rows
- Regenerate plan slots from the start date; lists follow
- Kids: calorie targets blocked (Phase 3 feature anyway)

## Acceptance criteria

- [ ] Days before the start date are untouched
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-022: Dated diet changes ("starting keto next month")`, with a summary of what changed and where

## Tests to write

- Tests for date boundaries and member scoping (only that member's portions change)

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
