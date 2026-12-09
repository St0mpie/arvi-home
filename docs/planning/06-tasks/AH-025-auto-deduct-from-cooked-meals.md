# AH-025: Auto-deduct from cooked meals

**Drop:** 1  
**Milestone:** M4 Pantry and photo stock-taking  
**Depends on:** AH-024, AH-020  
**Read first:** `05-ai/rule-enforcement.md`  
**Requirements:** AH-MEAL-10, AH-PAN-03, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Cooking a planned meal takes its ingredients out of stock.

## Scope

- Mode from `pantry_settings`: on plan date (nightly job) or on "cooked" confirmation (default)
- Scaled by portions of eating members
- Skipped or eating-out slots deduct nothing; undo writes a reversal movement

## Acceptance criteria

- [ ] Deduction never takes stock below zero; shortfall recorded as estimate drift for the next check
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-025: Auto-deduct from cooked meals`, with a summary of what changed and where

## Tests to write

- Tests for each mode, skip, undo

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
