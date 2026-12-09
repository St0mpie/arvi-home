# AH-031: Pantry screen, manual add and "do we have X?"

**Drop:** 1  
**Milestone:** M4 Pantry and photo stock-taking  
**Depends on:** AH-024, AH-029, AH-015  
**Read first:** `design/page-05-pantry.png`  
**Requirements:** AH-PAN-04, AH-PAN-05, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Anyone allowed can check stock from the shop.

## Scope

- Pantry screen per `design/page-05-pantry.png`: by place, running low, expiring, last checked, estimate markers where the number came from a photo
- Manual add, edit and quick adjust (plus and minus)
- Data-only tool `pantry.lookup` answers without a model call when the question is a simple lookup
- Empty state: "Your pantry is empty. Take photos of your shelves, or say what you have."

## Acceptance criteria

- [ ] "Do we have potatoes?" answers from data in under 1 second on a warm cache
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-031: Pantry screen, manual add and "do we have X?"`, with a summary of what changed and where

## Tests to write

- Widget tests; lookup tests with synonyms (aartappels)

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
