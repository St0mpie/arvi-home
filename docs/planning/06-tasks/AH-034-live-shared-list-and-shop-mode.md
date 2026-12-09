# AH-034: Live shared list and shop mode

**Drop:** 1  
**Milestone:** M5 Shopping  
**Depends on:** AH-032, AH-015  
**Read first:** `design/page-06-shopping.png`  
**Requirements:** AH-SHOP-04, AH-NFR-06, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Everyone sees ticks and additions straight away.

## Scope

- Server-sent events per list; optimistic updates in the app
- Add by voice or text (guarded), tick, untick, who added and ticked
- Shop mode: big tick boxes, ticked items drop down

## Acceptance criteria

- [ ] Two members ticking the same item at once ends consistent
- [ ] Offline queueing is not in Phase 1 (online-first, as Tradesman); show a clear "no connection" banner
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-034: Live shared list and shop mode`, with a summary of what changed and where

## Tests to write

- Concurrency test; guarded add from chat and UI

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
