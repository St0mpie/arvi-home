# AH-027: Photo stock-taking: AI vision detection and catalogue matching

**Drop:** 1  
**Milestone:** M4 Pantry and photo stock-taking  
**Depends on:** AH-026, AH-007  
**Read first:** `05-ai/photo-stock-taking.md`, `07-testing/photo-stock-tests.md`  
**Requirements:** AH-PHOTO-03, AH-PHOTO-04, AH-PHOTO-05, AH-PHOTO-06, AH-PHOTO-14, AH-NFR-05, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Turn photos into a proposed product list: name, estimated quantity or size, category and confidence.

## Scope

- `ai.Provider.Vision` call per area (all photos of that area together) with a strict JSON schema: name, size text, category, estimated quantity and unit, quantity basis (counted, fill estimate, unknown), confidence, flags
- Prompt rules: report only what is visible; never guess a label that cannot be read (use `label_unreadable`); mark decanted or opaque containers; ignore people and documents in the frame
- De-duplicate the same item seen in several photos of one area (`seen_in_other_photo`)
- Match each item to the catalogue: alias, then embedding above a threshold, else leave unmatched for the member; apply allergen tags from the matched product and ingredient; a new product created from a photo starts with allergen status `unknown` (D-006)
- Compute `allergen_warning` for members whose allergy rule matches the matched product
- Items under 0.70 confidence get `low_confidence`
- Metering: tokens and cost per session into `stock_photo_session` and `ai_usage_daily`; per-household monthly photo caps by plan (`05-ai/cost-guardrails.md`)

## Acceptance criteria

- [ ] Detection never writes `pantry_item` or `stock_movement` (nothing is saved until AH-028)
- [ ] Unknown allergen information is held, never treated as safe
- [ ] A session over its cap fails with a clear message, not a silent partial result
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-027: Photo stock-taking: AI vision detection and catalogue matching`, with a summary of what changed and where

## Tests to write

- Fake-provider tests with scripted detections: low confidence flagged, unreadable label flagged, duplicate across photos merged, allergen warning for a peanut-allergic member, new product gets `unknown`
- Cap and cost tests
- Eval set (live, nightly): 30 synthetic or consented shelf photos scored for name and quantity accuracy

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
