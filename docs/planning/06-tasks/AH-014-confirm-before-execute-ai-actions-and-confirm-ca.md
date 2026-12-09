# AH-014: Confirm-before-execute: AI actions and confirm cards

**Drop:** 1  
**Milestone:** M2 Chat, voice and AI core  
**Depends on:** AH-013  
**Read first:** `05-ai/ai-tools.md`  
**Requirements:** AH-CHAT-03, AH-CHAT-10, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The AI proposes; a person with the right permission confirms.

## Scope

- Migration `ai_action`; tools that change data create a proposal with preview
- Confirm and reject endpoints re-check permission at decision time
- Chat cards render the preview with Confirm and Cancel
- Expiry after 24 hours

## Acceptance criteria

- [ ] Nothing changes in the database until confirm (except read-only tools)
- [ ] A member who lost permission between proposal and confirm cannot confirm
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-014: Confirm-before-execute: AI actions and confirm cards`, with a summary of what changed and where

## Tests to write

- Tests for each status transition and the permission re-check

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
