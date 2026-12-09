# AH-033: Weekly "check these are finished or running low" section

**Drop:** 1  
**Milestone:** M5 Shopping  
**Depends on:** AH-032  
**Read first:** `01-product/decisions-log.md#d-002`  
**Requirements:** AH-PAN-08, AH-SHOP-03, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Each weekly list starts with the items the plan expects to have run out (D-002).

## Scope

- Migration `list_check_item`
- For each weekly list: pantry items whose expected remaining (ledger minus planned use up to the next shop) is zero or below low level
- Answers: still have, running low, finished; low and finished create list items through the guard; still have writes a `check_adjust`

## Acceptance criteria

- [ ] Section appears at the top of the weekly list and in the weekly reminder
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-033: Weekly "check these are finished or running low" section`, with a summary of what changed and where

## Tests to write

- Tests: expected-remaining maths; answers produce the right movements and items; allergen guard still applies

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
