# AH-013: Chat backend with a provider-agnostic AI adapter and permission-filtered tools

**Drop:** 1  
**Milestone:** M2 Chat, voice and AI core  
**Depends on:** AH-006  
**Read first:** `05-ai/ai-tools.md`, `07-testing/permission-tests.md`  
**Requirements:** AH-PERM-07, AH-PERM-08, AH-CHAT-02, AH-CHAT-04, AH-CHAT-10, AH-CHAT-12, AH-PAN-05, AH-NFR-04, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Messages in, answers and tool calls out, never exposing what the member may not see.

## Scope

- Migrations: `conversation`, `message`
- `ai.Provider` interface (chat, tool calls, structured output, vision, embeddings). Vision is needed in Drop 1 for photo stock-taking; one implementation chosen by Tech Planner (T-02), plus a fake for tests
- Tool registry: each tool declares feature + level; the registry passed to the model is filtered by the member's effective permissions; executor re-checks before running
- Context builder loads only permitted data (no budget figures for members without budget view)
- Streaming replies to the app (SSE)

## Acceptance criteria

- [ ] A member without budget view asking "how much is left for groceries?" gets a polite "you don't have access to the budget" and no figures
- [ ] Tool call for a feature the member lacks is refused even if the model invents it
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-013: Chat backend with a provider-agnostic AI adapter and permission-filtered tools`, with a summary of what changed and where

## Tests to write

- Tests with the fake provider: forbidden tool not offered; forced forbidden tool call refused; prompt context snapshot contains no budget data for restricted member

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
