# AH-023: Meals screens: month, week, day, recipe card

**Drop:** 1  
**Milestone:** M3 Meals  
**Depends on:** AH-020, AH-010  
**Read first:** `design/page-04-meals.png`, `07-testing/empty-states.md`  
**Requirements:** AH-MEAL-01, AH-MEAL-09, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Browse the plan by tapping, per `design/page-04-meals.png`.

## Scope

- Month grid, week strip, day view with each member's portion or swap
- Needs-choice slots highlighted with safe options
- Empty state: "No plan yet. Say: plan December for us."

## Acceptance criteria

- [ ] Screens only render data; all logic in providers
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-023: Meals screens: month, week, day, recipe card`, with a summary of what changed and where

## Tests to write

- Widget tests: empty, needs_choice, full month

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
