# AH-042: Slip upload, storage and extraction to staged lines

**Drop:** 2  
**Milestone:** M7 Slips  
**Depends on:** AH-041, AH-013  
**Read first:** `05-ai/slip-reading.md`, `design/page-07-slip-scan.png`  
**Requirements:** AH-SLIP-01, AH-SLIP-02, AH-SLIP-09, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Snap a slip; Arvi reads every line and checks the sums.

## Scope

- Migrations: `receipt`, `receipt_line`
- Upload to S3 (MinIO locally) with server-side encryption; several photos per slip; PDF invoices
- Vision extraction to structured lines (T-04); sum check in code; duplicate detection by hash and store+date+total
- Status `review` until confirmed

## Acceptance criteria

- [ ] Nothing reaches pantry or budget before confirmation
- [ ] Images never sent to logs
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-042: Slip upload, storage and extraction to staged lines`, with a summary of what changed and where

## Tests to write

- Fake-provider tests: sum mismatch forces review; duplicate refused

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
