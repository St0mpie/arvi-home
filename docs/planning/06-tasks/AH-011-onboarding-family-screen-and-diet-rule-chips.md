# AH-011: Onboarding, Family screen and diet rule chips

**Drop:** 1  
**Milestone:** M1 App shell and family set-up  
**Depends on:** AH-008, AH-010  
**Read first:** `design/page-14-family.png`, `07-testing/empty-states.md`  
**Requirements:** AH-AUTH-04, AH-HH-02, AH-HH-07, AH-HH-08, AH-DIET-10, AH-DIET-11, AH-PRIV-01, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

A new owner sets up the household in a few minutes, by chat or by tapping.

## Scope

- Onboarding: privacy notice, create household, add members (kids: name only), rules per member, invite partner. The pantry set-up step is added by the pantry set-up task later in Drop 1
- Family screen per `design/page-14-family.png`: members, roles, rule chips (all strict; "Rule: Peanut allergy")
- Allergy disclaimer shown when the first allergy is added
- Empty state: "Just you so far. Invite your partner or add the kids."

## Acceptance criteria

- [ ] Concept text "Prefers / Rather not" is NOT built (D-001); every chip is a rule
- [ ] Kid members show a name and rules only: no login, invite, age or contact option
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-011: Onboarding, Family screen and diet rule chips`, with a summary of what changed and where

## Tests to write

- Widget tests for empty, one member, full family
- Integration test: onboarding end to end against the API

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
