# AH-016: Household memory facts with pgvector retrieval

**Drop:** 1  
**Milestone:** M2 Chat, voice and AI core  
**Depends on:** AH-013  
**Read first:** `03-data-model/02-chat-memory-ai.md`  
**Requirements:** AH-PERM-08, AH-CHAT-08, AH-CHAT-09, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

"We shop on Saturdays at Checkers" is remembered and recalled for allowed members.

## Scope

- Migration `memory_fact` with `vector` column and HNSW index
- Fact extraction tool (proposal for anything sensitive), supersede logic
- Retrieval filtered by household and by feature permission before ranking

## Acceptance criteria

- [ ] Diet rules and allergies are never stored as memory facts (they go to `diet_rule`)
- [ ] Budget-tagged facts never returned to members without budget view
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-016: Household memory facts with pgvector retrieval`, with a summary of what changed and where

## Tests to write

- Retrieval tests with mixed-feature facts and restricted members

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
