# AH-008: Diet rules and allergies per member (strict), with health-data consent

**Drop:** 1  
**Milestone:** M0 Foundation, adult sign-in, household and safety core  
**Depends on:** AH-005, AH-007  
**Read first:** `01-product/decisions-log.md#d-001`, `03-data-model/03-food-reference-diet-allergens.md`  
**Requirements:** AH-PERM-10, AH-DIET-01, AH-DIET-02, AH-DIET-10, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Each member's rules stored as data, all strict (D-001).

## Scope

- Migrations: `diet_rule`, `diet_profile`, `consent_record`
- Endpoints to add, list and archive rules per member; kinds `allergy`, `exclude`, `lifestyle`
- Recording an allergy or diet profile requires a `health_data` consent for that member (given by an owner or adult for kids, who are stored by name only)
- Any rule change bumps the household `rules_hash` and enqueues re-validation of the active plan and lists (stub the job until AH-020/AH-032)

## Acceptance criteria

- [ ] No "prefer not" kind exists anywhere in schema or API
- [ ] Without consent, the API refuses allergy rules with a message that explains why
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-008: Diet rules and allergies per member (strict), with health-data consent`, with a summary of what changed and where

## Tests to write

- Service tests for consent gating, archive, rules_hash change

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
