# AH-051: Bring your ChatGPT history (optional)

**Drop:** 2  
**Milestone:** M9 Drop 2 release  
**Depends on:** AH-041  
**Read first:** `05-ai/ai-tools.md`  
**Requirements:** AH-CHAT-11, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Paste rules, recipes and (Drop 2) a budget from ChatGPT to start fast.

## Scope

- Paste box in onboarding and chat; AI extracts rules, favourite recipes, store and budget lines as proposals
- Every extracted rule confirmed by a person; allergies need consent

## Acceptance criteria

- [ ] Nothing is saved without confirmation
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-051: Bring your ChatGPT history (optional)`, with a summary of what changed and where

## Tests to write

- Fake-provider test with a sample pasted export

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
