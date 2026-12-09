# AH-037: Shopping screens

**Drop:** 1  
**Milestone:** M5 Shopping  
**Depends on:** AH-034, AH-035  
**Read first:** `design/page-06-shopping.png`, `07-testing/empty-states.md`  
**Requirements:** AH-SHOP-09, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Lists by tapping, per `design/page-06-shopping.png`.

## Scope

- Tabs or segmented control inside the screen (not a bottom bar): Meat, Monthly, Week 1 to 4, Extras
- Running-low section at the top of weekly lists. Estimated list totals show to anyone with shopping view (they are estimates from your own prices, not budget data)
- "I'm home: add what I bought to the pantry" card (see mark bought)
- Empty state: "No lists yet. Make a meal plan, or just say: add milk."

## Acceptance criteria

- [ ] Matches concept; works at 390 px width
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-037: Shopping screens`, with a summary of what changed and where

## Tests to write

- Widget tests: empty, blocked-item banner for owner, restricted member

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
