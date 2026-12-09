# AH-038: Today screen (Drop 1)

**Drop:** 1  
**Milestone:** M6 Drop 1 finish and release  
**Depends on:** AH-023, AH-031, AH-037  
**Read first:** `design/page-03-today.png`  
**Requirements:** AH-PAN-08, AH-TODAY-01, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The family's day at a glance, filtered by permission and flags.

## Scope

- Cards: today's meals, this week's shop and running-low items, low pantry stock, stock check due, pending confirms
- Not built in Drop 1: grocery money left (budget, added in Drop 2) and the Phase 2/3 cards in the concept (fetch times, chores, warranty)

## Acceptance criteria

- [ ] Each card hides cleanly when its feature is off or not permitted
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-038: Today screen (Drop 1)`, with a summary of what changed and where

## Tests to write

- Golden tests: owner, adult, new household

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
