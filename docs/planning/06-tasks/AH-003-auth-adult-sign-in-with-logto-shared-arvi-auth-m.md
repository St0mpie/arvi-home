# AH-003: Auth: adult sign-in with Logto (shared Arvi auth), minimal data

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** AH-002  
**Read first:** `04-api/endpoints.md#auth`  
**Requirements:** AH-AUTH-01, AH-AUTH-02, AH-AUTH-03, AH-AUTH-04, AH-AUTH-05, AH-AUTH-06, AH-AUTH-07, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Adults sign in with Logto; a signed-in request resolves to an `app_user` and, per household, a `member`. Kids never sign in.

## Scope

- Logto is the shared sign-in for all Arvi products (D-013). Logto Cloud is acceptable given the minimal data; self-hosting stays an option, so keep the issuer URL and JWKS in config only
- Port the Tradesman Logto JWT middleware; verify issuer, audience and expiry
- `app_user` migration: name, and email or phone (CHECK that at least one exists). Nothing else is collected (D-012)
- First sign-in creates the `app_user`; sign-in methods limited to email or phone (no social login in Phase 1)
- Dev-only login endpoint behind a build flag, as on Tradesman; removed from production builds
- Request context carries the user id; household id comes from the route `/households/{hid}/...` and is checked against membership

## Acceptance criteria

- [ ] Unauthenticated calls get 401; a user calling a household they are not a member of gets 404 (do not reveal existence)
- [ ] No table or log stores anything about a user beyond name, email or phone and the Logto subject
- [ ] No kid or child record can be linked to an `app_user`
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-003: Auth: adult sign-in with Logto (shared Arvi auth), minimal data`, with a summary of what changed and where

## Tests to write

- Middleware tests: valid, expired, wrong audience, wrong issuer, no membership
- Migration test: CHECK rejects a user with neither email nor phone

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
