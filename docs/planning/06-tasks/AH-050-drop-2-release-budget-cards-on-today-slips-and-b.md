# AH-050: Drop 2 release: budget cards on Today, slips and budget switched on, beta update

**Drop:** 2  
**Milestone:** M9 Drop 2 release  
**Depends on:** AH-049, AH-045, AH-048  
**Read first:** `07-testing/beta-test-plan.md`  
**Requirements:** AH-PERM-01, AH-TODAY-02, AH-BUD-07, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Slips and budget go live for the beta households, owners first.

## Scope

- Set `feature.available = true` for `slips` and `budget`; Today shows "grocery money left" for members with budget view
- Beta update through TestFlight, Play internal testing and the web; update the beta onboarding checklist
- Smoke test script: scan a slip, confirm, budget moves, permission checks

## Acceptance criteria

- [ ] Budget stays owners-only by default; adults see nothing until an owner changes it
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-050: Drop 2 release: budget cards on Today, slips and budget switched on, beta update`, with a summary of what changed and where

## Tests to write

- Re-run the permission matrix with budget available; Today golden tests for owner, adult without budget, adult with budget view

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
