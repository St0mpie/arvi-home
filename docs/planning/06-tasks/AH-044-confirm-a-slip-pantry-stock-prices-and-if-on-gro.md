# AH-044: Confirm a slip: pantry stock, prices and (if on) grocery spend

**Drop:** 2  
**Milestone:** M7 Slips  
**Depends on:** AH-043, AH-024  
**Read first:** `05-ai/slip-reading.md`  
**Requirements:** AH-SLIP-04, AH-SLIP-05, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

One confirm updates stock, prices and (if on) the budget.

## Scope

- On confirm: `purchase` movements for food lines with `add_to_pantry`; price points; grocery actuals to the `groceries` category when budget is on
- **Reconcile with mark bought:** lines that match items already marked bought on a list in the same shop (same product, within 3 days) update those movements instead of adding a second one, so stock is never counted twice
- New products created from slips get allergen status `unknown` until tagged (so they cannot reach lists in allergy households until verified)

## Acceptance criteria

- [ ] Budget off: confirm still works and writes no budget data
- [ ] Slip confirm needs `slips:edit`; budget line mapping visible only with budget view
- [ ] A slip never doubles stock for items already marked bought
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-044: Confirm a slip: pantry stock, prices and (if on) grocery spend`, with a summary of what changed and where

## Tests to write

- Transaction test: all or nothing; budget-off test; mark-bought reconciliation test

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
