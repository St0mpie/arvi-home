# AH-036: Notifications, weekly shop reminder and Sixty60 or WhatsApp share

**Drop:** 1  
**Milestone:** M5 Shopping  
**Depends on:** AH-032  
**Read first:** `05-ai/budget-nudges.md`  
**Requirements:** AH-PERM-09, AH-SHOP-07, AH-TODAY-03, AH-TODAY-04, AH-TODAY-05, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The weekly nudge and a one-tap copy of the list.

## Scope

- Migrations: `device`, `notification`, `reminder_schedule`
- Push via the provider chosen in T-05; in-app inbox
- Weekly reminder on the chosen day with this week's list and the running-low section
- Copy as clean text grouped for Sixty60; share sheet (WhatsApp)
- Deliver the monthly stock-check reminder created by the stock check task

## Acceptance criteria

- [ ] Notifications are filtered by permission at send time; no budget amounts in push text
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-036: Notifications, weekly shop reminder and Sixty60 or WhatsApp share`, with a summary of what changed and where

## Tests to write

- Scheduler tests; permission filter test

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
