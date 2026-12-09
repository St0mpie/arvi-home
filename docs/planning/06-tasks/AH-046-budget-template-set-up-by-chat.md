# AH-046: Budget template set up by chat

**Drop:** 2  
**Milestone:** M8 Budget (basic)  
**Depends on:** AH-014, AH-005, AH-041  
**Read first:** `design/page-08-budget.png`, `03-data-model/08-budget.md`  
**Requirements:** AH-BUD-01, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

A simple household budget built by talking, owners only by default.

## Scope

- Migrations: `budget`, `budget_section`, `budget_category`, `budget_allocation`
- Template: income per earner, fixed debit orders, monthly variable spend, buffer, savings, left over (totals in code)
- Set up by chat ("our payday is the 25th", "groceries R4,500") as AI proposals; manual edit as fallback
- Upload of an existing budget is NOT in Phase 1 (Phase 3)

## Acceptance criteria

- [ ] Default permission: owners `manage`, adults `none`, kids `none`
- [ ] Totals always computed in Go
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-046: Budget template set up by chat`, with a summary of what changed and where

## Tests to write

- Totals tests; permission tests on every budget endpoint

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
