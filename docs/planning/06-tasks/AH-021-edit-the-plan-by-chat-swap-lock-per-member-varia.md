# AH-021: Edit the plan by chat: swap, lock, per-member variations

**Drop:** 1  
**Milestone:** M3 Meals  
**Depends on:** AH-020  
**Read first:** `02-design/chat-voice-intents.md`  
**Requirements:** AH-MEAL-06, AH-MEAL-07, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

"Swap Wednesday for something with chicken" works and stays safe.

## Scope

- Tools: swap slot, lock slot, set member variation, mark eating out
- Every edit re-runs the validator on affected slots
- Unbought list items follow plan changes (hook for AH-032)

## Acceptance criteria

- [ ] A manual swap to an unsafe recipe is refused with the reason
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-021: Edit the plan by chat: swap, lock, per-member variations`, with a summary of what changed and where

## Tests to write

- Tests per tool including the unsafe swap

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
