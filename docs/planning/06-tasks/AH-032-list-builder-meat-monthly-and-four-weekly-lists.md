# AH-032: List builder: meat, monthly and four weekly lists, all through the AllergenGuard

**Drop:** 1  
**Milestone:** M5 Shopping  
**Depends on:** AH-009, AH-020, AH-024  
**Read first:** `design/page-06-shopping.png`, `05-ai/rule-enforcement.md`  
**Requirements:** AH-DIET-05, AH-DIET-07, AH-DIET-08, AH-DIET-09, AH-DIET-11, AH-SHOP-01, AH-SHOP-02, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

One request builds every list for the month.

## Scope

- Migrations: `shopping_list`, `list_item`, `blocked_item`
- Total ingredients for the period, subtract stock, convert to products and pack sizes, split by category and shelf life
- Every item passes `AllergenGuard`; blocked items go to `blocked_item` and the owner sees a summary
- Estimated prices from `price_point` when available
- Rebuild only unbought items when the plan changes

## Acceptance criteria

- [ ] No code path inserts a `list_item` without the guard (repository method is private to ShoppingService; DB trigger as backstop)
- [ ] A rules change removes newly unsafe items from open lists and notifies owners
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-032: List builder: meat, monthly and four weekly lists, all through the AllergenGuard`, with a summary of what changed and where

## Tests to write

- Allergen tests A-10 to A-20; list totals and splitting tests; plan-change rebuild test

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
