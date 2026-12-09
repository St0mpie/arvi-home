# AH-005: Feature flags and member permissions (resolver)

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** AH-004  
**Read first:** `04-api/permissions.md`, `01-product/decisions-log.md#d-003`  
**Requirements:** AH-HH-04, AH-PERM-01, AH-PERM-02, AH-PERM-03, AH-PERM-04, AH-PERM-05, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

One function answers "what may this member do with this feature?".

## Scope

- Migrations and seeds: `feature`, `household_feature`, `role_default_permission`, `member_permission`
- Seed defaults from `04-api/permissions.md`, with `slips` and `budget` seeded `available = false` until Drop 2
- `Permissions.Effective(ctx, member, feature) -> level` with the rules: owner = manage; feature off = none; override else role default; kids max `view` on Phase 1 features they appear in, `none` on budget
- Owner-only endpoints to toggle features and set member levels; every change audited
- Cache per request; invalidate on change

## Acceptance criteria

- [ ] Matches the matrix in `04-api/permissions.md` exactly
- [ ] Turning a feature off hides it for everyone except the setting itself; turning it on restores previous overrides
- [ ] Non-owners can never raise their own or anyone's level
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-005: Feature flags and member permissions (resolver)`, with a summary of what changed and where

## Tests to write

- Table-driven test over every role x feature x flag state
- Test: adult with budget `none` gets `none` even if the role default changes later and an override exists for another member

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
