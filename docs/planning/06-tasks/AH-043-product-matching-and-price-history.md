# AH-043: Product matching and price history

**Drop:** 2  
**Milestone:** M7 Slips  
**Depends on:** AH-042  
**Read first:** `05-ai/slip-reading.md`  
**Requirements:** AH-SLIP-03, AH-SLIP-06, AH-SLIP-07, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

"FF MLK 2L" becomes full-cream milk 2 L, and Arvi remembers.

## Scope

- Migration: `receipt_line` product match uses the existing `product_alias` table (source `slip`)
- Match order: alias per store, embedding similarity above threshold, ask the user
- Price points (`source = receipt`) written on confirm; "what did we pay for chicken fillets?" tool

## Acceptance criteria

- [ ] A confirmed alias is used next time without asking
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-043: Product matching and price history`, with a summary of what changed and where

## Tests to write

- Matching tests with a fixture set of 50 real-style SA slip lines (synthetic, no real household data)

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
