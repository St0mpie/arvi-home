# AH-004: Households, adult members, kids by name only, and adult invites

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** AH-003  
**Read first:** `03-data-model/01-core-household-access.md`, `design/page-14-family.png`  
**Requirements:** AH-AUTH-07, AH-HH-01, AH-HH-02, AH-HH-03, AH-HH-04, AH-HH-05, AH-HH-06, AH-HH-09, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Create a household, add adults and kids, and invite adults by link or QR. A kid is just a name.

## Scope

- Migrations: `household`, `member`, `invite`
- Creating a household makes the creator `owner` and `is_primary_owner`
- Add adult or owner member: invite flow with a one-time token (hash stored), 7-day expiry; accepting links the Logto login to the member row
- Add kid: **name only** (and the optional portion factor). No login, invite, email, phone, date of birth, age or photo. The API and the service both reject any such field on a kid
- Endpoints in `04-api/endpoints.md#family`

## Acceptance criteria

- [ ] Exactly one primary owner per household (partial unique index + service check)
- [ ] Primary owner cannot be removed, demoted or have their access reduced
- [ ] A kid member can never have a `user_id`, an invite or contact details (DB CHECK, service check and API validation)
- [ ] `helper` role is rejected with a clear error (reserved for later)
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-004: Households, adult members, kids by name only, and adult invites`, with a summary of what changed and where

## Tests to write

- Service tests for each rule above
- Invite token reuse, expiry and revocation tests (adults only)
- Test: creating an invite for a kid returns 422

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
