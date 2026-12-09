# AH-030: Monthly stock check: photo first, with voice and tick-list

**Drop:** 1  
**Milestone:** M4 Pantry and photo stock-taking  
**Depends on:** AH-024, AH-028, AH-027  
**Read first:** `design/page-05-pantry.png`, `05-ai/photo-stock-taking.md`, `01-product/decisions-log.md#d-002`  
**Requirements:** AH-PAN-06, AH-PHOTO-07, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Once a month, correct the numbers before the big shop (D-002), mostly by taking photos (D-011).

## Scope

- Migrations: `stock_check`, `stock_check_line`
- Monthly check schedule on the configured day (delivery of the reminder is wired by the notifications task); the check opens with "take photos of your pantry, fridge and freezer"
- Photo method: runs a photo session with purpose `monthly_check`; the diff against current stock shows only what changed or ran low (see `05-ai/photo-stock-taking.md`); items expected but not seen are asked about, never zeroed automatically
- Voice ("we still have 2 kg potatoes") and tick-list (plus and minus) remain as the quick alternatives
- Adjustments written as `check_adjust` movements only when the member confirms
- Partial checks allowed; unchecked lines use estimates and the lists say so

## Acceptance criteria

- [ ] Only one open check per household per month
- [ ] Photo check never saves anything before the member confirms the review list
- [ ] Items not seen in photos are asked about ("finished, or just out of view?") and never auto-zeroed
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-030: Monthly stock check: photo first, with voice and tick-list`, with a summary of what changed and where

## Tests to write

- Tests: diff kinds (same, increase, decrease, new, not_seen), same-hidden-by-default, partial completion, adjustment movements
- Voice parse to lines (fake provider)

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
