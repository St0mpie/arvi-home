# AH-017: Voice input and spoken replies

**Drop:** 1  
**Milestone:** M2 Chat, voice and AI core  
**Depends on:** AH-015  
**Read first:** `02-design/chat-voice-intents.md`  
**Requirements:** AH-CHAT-05, AH-CHAT-06, AH-CHAT-07, AH-NFR-09, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Talk instead of type, in South African English.

## Scope

- On-device speech recognition first (en-ZA, fallback en-GB) via a platform plugin; web uses the browser speech API like the Tradesman demo (T-03)
- Push-to-talk on the mic button; hands-free toggle in settings; auto-send after speaking (setting)
- Spoken replies with device text-to-speech, off by default
- Transcript shows before sending; message stored as text with channel `voice`; audio never stored

## Acceptance criteria

- [ ] Works offline for recognition on devices that support on-device speech
- [ ] Mic permission asked once per device
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-017: Voice input and spoken replies`, with a summary of what changed and where

## Tests to write

- Widget tests for mic states; manual test script in `07-testing/test-plan.md`

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
