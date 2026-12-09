# AH-035: Mark bought: restock the pantry from the shopping list (manual fallback, no slip needed)

**Drop:** 1  
**Milestone:** M5 Shopping  
**Depends on:** AH-032, AH-024  
**Read first:** `03-data-model/06-shopping-lists.md`, `07-testing/photo-stock-tests.md`  
**Requirements:** AH-SHOP-05, AH-SHOP-06, AH-SHOP-08, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Drop 1 has no slip scanning, so shopping lists restock the pantry directly.

## Scope

- In shop mode, tick = in the trolley. At home, "I'm home: add what I bought" shows ticked items with quantity (editable) and an optional price; Confirm marks them `bought` and writes `purchase` movements
- Per-item "Mark bought" by tap or voice ("we bought 2 kg of rice and the milk")
- Quantity defaults to the list quantity; items bought but not on the list can be added; unticked items stay open for next time
- Optional price becomes a manual `price_point`, feeding list estimates
- Unit conversion through `internal/units`; new items create `pantry_item` rows
- Photo restock stays available: photograph the shelves after the shop and review the increases

## Acceptance criteria

- [ ] Nothing restocks until the member confirms
- [ ] Marking an item bought twice is refused
- [ ] Restock never bypasses the AllergenGuard: items already passed it when they were listed
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-035: Mark bought: restock the pantry from the shopping list (manual fallback, no slip needed)`, with a summary of what changed and where

## Tests to write

- Tests: ledger and projection agree; partial buy; bought not on list; price becomes price_point; double-mark refused

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
