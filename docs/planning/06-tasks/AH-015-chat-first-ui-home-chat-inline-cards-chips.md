# AH-015: Chat-first UI: home chat, inline cards, chips

**Drop:** 1  
**Milestone:** M2 Chat, voice and AI core  
**Depends on:** AH-010, AH-014  
**Read first:** `design/page-03-today.png`, `02-design/chat-voice-intents.md`  
**Requirements:** AH-CHAT-01, AH-CHAT-12, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Opening the app lands in chat with today's context, as in the concepts.

## Scope

- Chat panel with message list, streaming, inline cards (list, plan, stock, budget line, confirm)
- Suggestion chips per screen ("Do we have potatoes?")
- Camera button opens slip scan (wired in AH-045)
- Tapping a card opens the matching sidebar screen

## Acceptance criteria

- [ ] Matches `design/page-03-today.png` chat panel layout
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-015: Chat-first UI: home chat, inline cards, chips`, with a summary of what changed and where

## Tests to write

- Widget tests per card type, including a restricted member (no budget card)

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
