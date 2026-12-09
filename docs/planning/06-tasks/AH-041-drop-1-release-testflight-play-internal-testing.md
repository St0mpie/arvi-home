# AH-041: Drop 1 release: TestFlight, Play internal testing, web build

**Drop:** 1  
**Milestone:** M6 Drop 1 finish and release  
**Depends on:** AH-040  
**Read first:** `07-testing/beta-test-plan.md`  
**Requirements:** AH-PRIV-07, AH-NFR-11, AH-NFR-13, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Six households can install and use meals, pantry and shopping.

## Scope

- App identifiers, icons, signing (no secrets in repo)
- TestFlight and Google Play internal testing tracks; web build on the QA host
- In-app feedback (voice note or text) and crash reporting (T-08)
- Beta onboarding checklist in `07-testing/beta-test-plan.md`

## Acceptance criteria

- [ ] A beta household can install, sign up, set up the family, photograph the pantry, get a plan and lists in under 20 minutes
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-041: Drop 1 release: TestFlight, Play internal testing, web build`, with a summary of what changed and where

## Tests to write

- Smoke test script run on iOS, Android and web

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
