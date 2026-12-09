# AH-002: Database foundation, household store choke-point and audit log

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** AH-001  
**Read first:** `03-data-model/README.md`, `03-data-model/01-core-household-access.md`  
**Requirements:** AH-DIET-06, AH-PRIV-08, AH-NFR-01, AH-NFR-02, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Migrations, sqlc, and the single way to touch household data.

## Scope

- goose wired to `db/migrations`, sqlc config, `make gen`
- `Store.Household(hid)` wrapper: every repository method takes it; `WithTx`
- Migration for enums shared across modules
- `audit_log` table and `Audit.Record(ctx, ...)` helper
- Revoke UPDATE/DELETE on append-only tables for the API role (role created in migration)

## Acceptance criteria

- [ ] A repository cannot be constructed without a household id (compile-time, not convention)
- [ ] Integration tests run against real Postgres via testcontainers-go
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-002: Database foundation, household store choke-point and audit log`, with a summary of what changed and where

## Tests to write

- Test: query through Store.Household(A) never returns rows of household B
- Test: API role cannot UPDATE or DELETE `audit_log`

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
