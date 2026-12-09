# AH-019: Recipes: library and AI-created recipes, always rule-checked

**Drop:** 1  
**Milestone:** M3 Meals  
**Depends on:** AH-009, AH-013  
**Read first:** `03-data-model/04-recipes-meal-plans.md`  
**Requirements:** AH-MEAL-01, AH-MEAL-02, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Recipes with resolved ingredients that the rules engine can check.

## Scope

- Migrations: `recipe`, `recipe_ingredient`
- Recipe CRUD; AI recipe tool returns structured recipe; every ingredient resolved to `ingredient` (ask the user when unclear)
- A recipe with unresolved lines cannot be used in a plan

## Acceptance criteria

- [ ] Recipe card screen shows ingredients and which members it is safe for
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-019: Recipes: library and AI-created recipes, always rule-checked`, with a summary of what changed and where

## Tests to write

- Tests: unresolved ingredient blocks plan use; AI recipe containing an allergen is flagged unsafe for that member

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
