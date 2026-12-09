# AH-049: Budget screen

**Drop:** 2  
**Milestone:** M8 Budget (basic)  
**Depends on:** AH-047, AH-010  
**Read first:** `design/page-08-budget.png`  
**Requirements:** AH-BUD-06, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Planned against actual in the family's own layout.

## Scope

- Screen per `design/page-08-budget.png` minus the upload button (Phase 3)
- Change history with undo
- Members without access never see the menu item

## Acceptance criteria

- [ ] Empty state: "No budget yet. Say: set up a simple budget for us."
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-049: Budget screen`, with a summary of what changed and where

## Tests to write

- Widget tests: empty, over budget, restricted member cannot navigate by URL (web)

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
