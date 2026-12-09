# AH-048: Grocery actuals, meal plan cost cap and budget nudges

**Drop:** 2  
**Milestone:** M8 Budget (basic)  
**Depends on:** AH-047, AH-044, AH-036  
**Read first:** `05-ai/budget-nudges.md`  
**Requirements:** AH-MEAL-11, AH-SHOP-08, AH-BUD-03, AH-BUD-04, AH-BUD-05, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The grocery budget adjusts itself from real slips.

## Scope

- Actuals from confirmed slips per budget month
- Cost cap passed to the planner when allowed
- Nudges: 80% and 100% of grocery budget, month-end suggestion for next month (see `05-ai/budget-nudges.md`), sent only to members with budget view

## Acceptance criteria

- [ ] Budget off: planner has no cap, lists still show estimates, no nudges
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-048: Grocery actuals, meal plan cost cap and budget nudges`, with a summary of what changed and where

## Tests to write

- Tests for thresholds, recipients, budget-off

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
