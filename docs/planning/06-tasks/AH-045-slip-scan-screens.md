# AH-045: Slip scan screens

**Drop:** 2  
**Milestone:** M7 Slips  
**Depends on:** AH-044, AH-015  
**Read first:** `design/page-07-slip-scan.png`  
**Requirements:** AH-SLIP-08, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Camera to review to confirm, per `design/page-07-slip-scan.png`.

## Scope

- Camera capture, multi-photo, PDF pick; review list with unclear lines highlighted; confirm card
- Empty state for the slips gallery

## Acceptance criteria

- [ ] Unclear lines need an answer or "skip" before confirm
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-045: Slip scan screens`, with a summary of what changed and where

## Tests to write

- Widget tests

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
