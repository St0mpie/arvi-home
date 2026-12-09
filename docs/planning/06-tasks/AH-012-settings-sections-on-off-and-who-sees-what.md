# AH-012: Settings: sections on/off and "who sees what"

**Drop:** 1  
**Milestone:** M1 App shell and family set-up  
**Depends on:** AH-005, AH-010  
**Read first:** `design/page-14-family.png`, `04-api/permissions.md`  
**Requirements:** AH-HH-05, AH-PERM-02, AH-PERM-05, AH-PERM-11, AH-CHAT-09, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The owner controls features per household and per member (D-003).

## Scope

- Settings > Sections: toggle available Phase 1 features (Today, Chat, Family always on). Slips and Budget are not shown until Drop 2 (`feature.available`)
- Family > Who sees what: per member, per feature level (none, view, edit, manage) with plain-language labels ("Can't see", "Can see", "Can change", "Can manage"). Adults only: kids have no login so have no permissions screen
- Changes confirmed with a summary ("Thandi will no longer see the shopping list")
- Only owners see these screens

## Acceptance criteria

- [ ] Non-owner never sees the settings UI and the API refuses them anyway
- [ ] A change takes effect on the other member's app on next request (no app restart)
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-012: Settings: sections on/off and "who sees what"`, with a summary of what changed and where

## Tests to write

- Widget and API tests for each toggle; audit entries written

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
