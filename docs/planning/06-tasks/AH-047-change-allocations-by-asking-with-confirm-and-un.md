# AH-047: Change allocations by asking, with confirm and undo

**Drop:** 2  
**Milestone:** M8 Budget (basic)  
**Depends on:** AH-046  
**Read first:** `05-ai/budget-nudges.md`  
**Requirements:** AH-BUD-02, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

"Move R500 from eating out to groceries" without touching a spreadsheet.

## Scope

- Migration `budget_change`
- Tool proposes before and after; confirm needs budget `manage`; scope this month or from this month
- Undo writes a reversing change; history list

## Acceptance criteria

- [ ] A change that makes the month negative is shown with a warning before confirm
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-047: Change allocations by asking, with confirm and undo`, with a summary of what changed and where

## Tests to write

- Tests for scope, undo, negative warning, permission

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
