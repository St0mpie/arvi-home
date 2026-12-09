# AH-001: Repo scaffold from the Tradesman platform patterns

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** nothing  
**Read first:** `CLAUDE.md`, `08-tech/stack-proposed.md`  
**Requirements:** AH-NFR-03, AH-NFR-10, AH-NFR-11, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

An empty but runnable monorepo: Go API, Postgres 16 with pgvector, Flutter app, all started by one command.

## Scope

- Folders `api/`, `app/`, `db/migrations/`, `docs/` (copy this planning folder into `docs/planning/`)
- `docker-compose.yml` with Postgres 16 + pgvector, Mailpit, MinIO (S3 stand-in); `Makefile` targets `up`, `down`, `test`, `lint`, `gen`
- Go module with `chi` router, config from env, structured logging, `/healthz`
- Flutter app (iOS, Android, web) with Riverpod and go_router, one placeholder screen
- CI workflow: `go vet`, `golangci-lint`, `go test`, `flutter analyze`, `flutter test`; `.env.example` only, `.gitignore` covers `.env*`

## Acceptance criteria

- [ ] `make up` then `curl /healthz` returns 200 with DB ping ok
- [ ] `make test` passes locally and in CI
- [ ] No secrets in the repo; `gitleaks` (or equivalent) step in CI passes
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-001: Repo scaffold from the Tradesman platform patterns`, with a summary of what changed and where

## Tests to write

- Health check handler test
- Config test: missing required env fails fast with a clear message

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
