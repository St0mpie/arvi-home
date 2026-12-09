# AH-024: Pantry items and the stock ledger

**Drop:** 1  
**Milestone:** M4 Pantry and photo stock-taking  
**Depends on:** AH-002, AH-007  
**Read first:** `03-data-model/05-pantry-stock.md`  
**Requirements:** AH-PAN-01, AH-PAN-02, AH-PAN-07, AH-PAN-08, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Stock you can trust: a ledger plus a rebuildable projection.

## Scope

- Migrations: `pantry_item` (with `qty_is_estimate`, `created_via`), `stock_movement` (kinds `initial`, `purchase`, `meal_use`, `check_adjust`, `waste`, `manual`, `reversal`), `pantry_settings`
- StockService is the only writer of `qty_on_hand`, in one transaction with the movement
- `RebuildPantryItem(id)`; unit conversions in `internal/units`; manual add and adjust endpoints

## Acceptance criteria

- [ ] Projection always equals the sum of movements
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-024: Pantry items and the stock ledger`, with a summary of what changed and where

## Tests to write

- Ledger/projection agreement test after every service method; append-only grant test

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
