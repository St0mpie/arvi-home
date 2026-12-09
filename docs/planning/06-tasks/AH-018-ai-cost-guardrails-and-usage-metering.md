# AH-018: AI cost guardrails and usage metering

**Drop:** 1  
**Milestone:** M2 Chat, voice and AI core  
**Depends on:** AH-013  
**Read first:** `05-ai/cost-guardrails.md`  
**Requirements:** AH-CHAT-04, AH-PHOTO-02, AH-PHOTO-14, AH-NFR-07, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Keep AI cost per household at or under R30 a month.

## Scope

- Migration `ai_usage_daily`; record tokens and estimated cost per call
- Per-household daily soft and hard caps by plan; heavy jobs (monthly plan, slip reading) counted separately
- Model routing: small model for chat and extraction, larger only for monthly plan generation (T-02)
- Prompt caching of static system prompt and household rules

## Acceptance criteria

- [ ] When the hard cap is hit, chat still answers from data-only tools ("do we have potatoes?") without calling the model where possible
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-018: AI cost guardrails and usage metering`, with a summary of what changed and where

## Tests to write

- Tests for caps and the data-only fallback

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
