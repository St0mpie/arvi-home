# AH-006: Permission enforcement on every endpoint (route registry)

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** AH-005  
**Read first:** `04-api/endpoints.md`, `07-testing/permission-tests.md`  
**Requirements:** AH-PERM-06, AH-PERM-07, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

No endpoint can exist without a declared permission, and responses never leak hidden features.

## Scope

- Route helper `r.Handle(method, path, perm(feature, level), handler)`; plain `r.Get` is banned by a lint rule or test
- Middleware returns 404 for features the member cannot view (do not confirm existence) and 403 for insufficient level on writes
- Response shaping: cross-feature payloads (e.g. Today) drop sections the member cannot view
- List of routes exported for tests

## Acceptance criteria

- [ ] A test walks every registered route and fails if any has no permission declared
- [ ] Hidden budget data never appears in any response for a member without budget view
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-006: Permission enforcement on every endpoint (route registry)`, with a summary of what changed and where

## Tests to write

- Generated permission matrix test: for each route, call as owner, adult (default), adult (budget none), kid-proxy, non-member; assert status codes
- Golden test on Today payload for a budget-less adult

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
