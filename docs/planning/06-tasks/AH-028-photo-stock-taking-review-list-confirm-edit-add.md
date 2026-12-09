# AH-028: Photo stock-taking: review list, confirm, edit, add, then save (never auto-save)

**Drop:** 1  
**Milestone:** M4 Pantry and photo stock-taking  
**Depends on:** AH-027  
**Read first:** `05-ai/photo-stock-taking.md`, `04-api/endpoints.md#photo-stock-taking`  
**Requirements:** AH-PAN-07, AH-PHOTO-06, AH-PHOTO-08, AH-PHOTO-09, AH-PHOTO-10, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The member checks every proposed item before anything touches the pantry.

## Scope

- Review endpoints: list items grouped (needs attention first: low confidence, unmatched, allergen warning, then confident), edit name, quantity, unit and place, reject, add by hand, merge duplicates
- Save endpoint writes `initial` movements (pantry set-up) or `check_adjust` movements (monthly check) and creates or updates `pantry_item` rows in **one transaction**, only for items the member confirmed or edited; `qty_is_estimate` stays true for fill-estimates
- Leaving the session without saving saves nothing; sessions expire after 7 days
- Unmatched confirmed items create a household product with allergen status `unknown` and show "needs an allergen check" to owners
- Everything saved is audited with who confirmed it

## Acceptance criteria

- [ ] No code path writes stock from a detected item whose status is `proposed`
- [ ] Save is refused unless the request lists the item ids being confirmed and `confirmed: true`
- [ ] The saved pantry matches the confirmed review list exactly
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-028: Photo stock-taking: review list, confirm, edit, add, then save (never auto-save)`, with a summary of what changed and where

## Tests to write

- Tests: proposed items never saved; edit then save; add by hand; reject; double-save is idempotent; ledger and projection agree after save
- Permission test: adult without pantry edit gets 403 on save

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
