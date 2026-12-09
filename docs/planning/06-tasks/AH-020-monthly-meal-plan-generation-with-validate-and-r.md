# AH-020: Monthly meal plan generation with validate and repair loop

**Drop:** 1  
**Milestone:** M3 Meals  
**Depends on:** AH-019  
**Read first:** `05-ai/rule-enforcement.md`, `design/page-04-meals.png`  
**Requirements:** AH-DIET-09, AH-MEAL-03, AH-MEAL-04, AH-MEAL-05, AH-MEAL-06, AH-NFR-05, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

A 30-day plan that never shows a rule breach.

## Scope

- Migrations: `meal_plan_settings`, `meal_plan`, `meal_slot`, `meal_slot_member`
- Generate as structured output; validate every slot for every eating member; send only failing slots back with reasons; up to 3 repair rounds; unsolved slots become `needs_choice`
- Plan becomes `active` only after the validator passes; stores `rules_hash` and report
- Re-validation job when rules change (from AH-008)
- Cost cap from the grocery budget only if budget is on and the requesting member has budget view

## Acceptance criteria

- [ ] There is no code path that shows or activates an unvalidated plan
- [ ] A rules change after activation re-validates before the plan is shown again
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-020: Monthly meal plan generation with validate and repair loop`, with a summary of what changed and where

## Tests to write

- Fake-provider tests: model returns a peanut dish for a peanut-allergic member, plan never activates with it
- Test: repair loop stops at 3 and marks needs_choice

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
