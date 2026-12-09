# AH-029: Photo stock-taking screens and the pantry set-up step in onboarding

**Drop:** 1  
**Milestone:** M4 Pantry and photo stock-taking  
**Depends on:** AH-028, AH-011, AH-015  
**Read first:** `design/page-05-pantry.png`, `05-ai/photo-stock-taking.md`, `07-testing/empty-states.md`  
**Requirements:** AH-HH-07, AH-PERM-11, AH-PHOTO-01, AH-PHOTO-08, AH-PHOTO-13, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Guided camera capture and a review list that is quick to correct. Used for first-time set-up and the monthly check.

## Scope

- Guided capture: choose Pantry, Fridge or Freezer; prompts such as "stand back so the whole shelf is in view", "one shelf at a time", "turn labels to the front"; several photos per area; retake a blurry one
- Review list screen: confidence chips, allergen warning chips, "needs a check" group first, tap to edit, swipe to reject, "Add item", Save only at the end
- Monthly check view: "Changed since last time" and "Running low", with "Same as before (N items)" collapsed; "Not seen" items ask "finished or just out of view?"
- Onboarding step "Set up your pantry" (skippable, can be done later); chat entry: "take photos of the fridge" opens the camera
- Limits shown plainly: "I can't see inside packets, closed tubs or behind other items. You decide what to keep."
- Empty and failure states: no camera permission, upload failed, vision failed (offer voice or tick-list), nothing detected

## Acceptance criteria

- [ ] Matches the concept style; mobile camera and web file picker both work
- [ ] The Save button is the only way to commit, and it shows a summary ("12 items added, 3 updated")
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-029: Photo stock-taking screens and the pantry set-up step in onboarding`, with a summary of what changed and where

## Tests to write

- Widget tests: review list states, low-confidence group, allergen warning, not-seen question, failure states
- Integration test: onboarding set-up end to end with the fake provider

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
