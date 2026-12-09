# AH-039: Empty states and brand-new household pass

**Drop:** 1  
**Milestone:** M6 Drop 1 finish and release  
**Depends on:** AH-038  
**Read first:** `07-testing/empty-states.md`  
**Requirements:** AH-HH-07, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Every screen holds up with no data (the second test pass Jeandre runs).

## Scope

- Walk every Drop 1 screen with a fresh household, including photo set-up with no photos taken and a review list with every item rejected; add an empty state per `07-testing/empty-states.md`
- Seed-free start: no demo data in production builds

## Acceptance criteria

- [ ] No screen throws, shows a spinner forever, or shows "null"
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-039: Empty states and brand-new household pass`, with a summary of what changed and where

## Tests to write

- Widget test per screen with an empty provider; integration test: new household to first plan

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
