# AH-040: POPIA: privacy notice, consents, export and delete

**Drop:** 1  
**Milestone:** M6 Drop 1 finish and release  
**Depends on:** AH-039  
**Read first:** `01-product/phase1-scope.md#popia`  
**Requirements:** AH-DIET-02, AH-PHOTO-11, AH-PRIV-01, AH-PRIV-02, AH-PRIV-03, AH-PRIV-04, AH-PRIV-05, AH-PRIV-06, AH-PRIV-08, AH-SLIP-09, AH-NFR-01, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Meet POPIA for a family app holding health and children's data.

## Scope

- Versioned privacy notice in-app; consent screens for health data and child data
- Export my household data (JSON + CSV zip)
- Delete household: erase personal fields and files; keep nothing identifiable
- Data minimisation checks: kids have no DOB, no photos, no login
- Shelf photos: consent purpose `images`; temporary storage, deleted after reading by default (D-016); never kept for training or analytics

## Acceptance criteria

- [ ] Information officer contact and notice reviewed by Jeandre before beta (not legal advice)
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-040: POPIA: privacy notice, consents, export and delete`, with a summary of what changed and where

## Tests to write

- Erase test: no PI left in any table or bucket for the household
- Test: after a photo session is processed, no image remains in the bucket and `file_key` is null (unless the owner chose keep until review is done, then gone within 24 hours)

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
