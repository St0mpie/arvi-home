# Phase 1 tasks

51 tasks in build order: **Drop 1** (AH-001 to AH-041, 41 tasks: sign-in, family, meals, pantry with photo stock-taking, shopping) and **Drop 2** (AH-042 to AH-051, 10 tasks: slips and budget). Each task is sized to about one Claude Code session and ends in one small PR. Work top to bottom; a task can start when everything in "Depends on" is merged.

## Sunday evening (start here)

AH-001 to AH-009 are the foundation, adult sign-in, household and safety core. Sunday evening realistically covers AH-001 to AH-004 (scaffold, database, adult sign-in with Logto, household and members with kids by name only). Carry on with AH-005 to AH-009 (permissions, feature flags, enforcement, allergens, diet rules and the rules engine) in the next sessions. Nothing from AH-010 onwards should start until AH-009's allergen tests are green.

## Requirements

Every task lists the requirement IDs it delivers (from `01-product/scope.md`, Scope v1.0). AH-NFR-12 (tests first, CI green, one small PR) applies to every task. If a task and the scope disagree, ask Jeandre before building.

## How to run a task with Claude

1. Open the task file and paste: "Read CLAUDE.md, then do `AH-0xx` from docs/planning/06-tasks. Plan first and list the files you will touch."
2. Approve the plan (or trim it).
3. Claude writes tests first for anything touching allergens, permissions, the stock ledger, or saving photo results.
4. Review the PR; merge only when the acceptance boxes are ticked.

## Milestones

| Milestone | Drop | Name | What it delivers |
| --- | --- | --- | --- |
| M0 | 1 | Foundation, adult sign-in, household and safety core | Sunday evening and the sessions straight after it. Drop 1. |
| M1 | 1 | App shell and family set-up | The Flutter shell (sidebar, no bottom nav), onboarding, Family and Settings screens. Drop 1. |
| M2 | 1 | Chat, voice and AI core | The chat-first experience with permission-filtered AI tools. Drop 1. |
| M3 | 1 | Meals | Recipes and validated monthly meal plans. Drop 1. |
| M4 | 1 | Pantry and photo stock-taking | Stock ledger, auto-deduct, photo pantry set-up, monthly photo-first stock check. Drop 1. |
| M5 | 1 | Shopping | Lists from the plan, running-low check, live shared lists, mark bought, weekly reminder. Drop 1. |
| M6 | 1 | Drop 1 finish and release | Today, empty states, POPIA, beta release of meals, pantry and shopping. |
| M7 | 2 | Slips | Slip scanning into pantry and prices. Drop 2. |
| M8 | 2 | Budget (basic) | Template budget by chat, change by asking, grocery actuals, nudges. Drop 2. |
| M9 | 2 | Drop 2 release | Today budget cards, beta update. Drop 2. |

Testing drops (estimates): alpha with the founding household at about build week 7 (meals); Drop 1 beta with about six households at about build week 13 to 14 (meals, pantry with photo stock-taking, shopping); Drop 2 at about build week 17 to 19 (slips and budget).

## Task list

| ID | Drop | Milestone | Task | Depends on | Requirements | File |
| --- | --- | --- | --- | --- | --- | --- |
| AH-001 | 1 | M0 | Repo scaffold from the Tradesman platform patterns | - | AH-NFR-03, AH-NFR-10, AH-NFR-11 | `AH-001-repo-scaffold-from-the-tradesman-platform-patter.md` |
| AH-002 | 1 | M0 | Database foundation, household store choke-point and audit log | AH-001 | AH-DIET-06, AH-PRIV-08, AH-NFR-01, AH-NFR-02 | `AH-002-database-foundation-household-store-choke-point.md` |
| AH-003 | 1 | M0 | Auth: adult sign-in with Logto (shared Arvi auth), minimal data | AH-002 | AH-AUTH-01, AH-AUTH-02, AH-AUTH-03, AH-AUTH-04, AH-AUTH-05, AH-AUTH-06, AH-AUTH-07 | `AH-003-auth-adult-sign-in-with-logto-shared-arvi-auth-m.md` |
| AH-004 | 1 | M0 | Households, adult members, kids by name only, and adult invites | AH-003 | AH-AUTH-07, AH-HH-01, AH-HH-02, AH-HH-03, AH-HH-04, AH-HH-05, AH-HH-06, AH-HH-09 | `AH-004-households-adult-members-kids-by-name-only-and-a.md` |
| AH-005 | 1 | M0 | Feature flags and member permissions (resolver) | AH-004 | AH-HH-04, AH-PERM-01, AH-PERM-02, AH-PERM-03, AH-PERM-04, AH-PERM-05 | `AH-005-feature-flags-and-member-permissions-resolver.md` |
| AH-006 | 1 | M0 | Permission enforcement on every endpoint (route registry) | AH-005 | AH-PERM-06, AH-PERM-07 | `AH-006-permission-enforcement-on-every-endpoint-route-r.md` |
| AH-007 | 1 | M0 | Allergen, ingredient and product reference data | AH-002 | AH-DIET-03, AH-DIET-08 | `AH-007-allergen-ingredient-and-product-reference-data.md` |
| AH-008 | 1 | M0 | Diet rules and allergies per member (strict), with health-data consent | AH-005, AH-007 | AH-PERM-10, AH-DIET-01, AH-DIET-02, AH-DIET-10 | `AH-008-diet-rules-and-allergies-per-member-strict-with.md` |
| AH-009 | 1 | M0 | Rules engine and AllergenGuard (pure Go, test-first) | AH-007, AH-008 | AH-DIET-04, AH-DIET-05, AH-DIET-06, AH-DIET-07, AH-DIET-09 | `AH-009-rules-engine-and-allergenguard-pure-go-test-firs.md` |
| AH-010 | 1 | M1 | Flutter app shell: sidebar and drawer, no bottom nav, theme | AH-001, AH-006 | AH-AUTH-01, AH-AUTH-05, AH-NFR-06, AH-NFR-08, AH-NFR-10, AH-NFR-14 | `AH-010-flutter-app-shell-sidebar-and-drawer-no-bottom-n.md` |
| AH-011 | 1 | M1 | Onboarding, Family screen and diet rule chips | AH-008, AH-010 | AH-AUTH-04, AH-HH-02, AH-HH-07, AH-HH-08, AH-DIET-10, AH-DIET-11, AH-PRIV-01 | `AH-011-onboarding-family-screen-and-diet-rule-chips.md` |
| AH-012 | 1 | M1 | Settings: sections on/off and "who sees what" | AH-005, AH-010 | AH-HH-05, AH-PERM-02, AH-PERM-05, AH-PERM-11, AH-CHAT-09 | `AH-012-settings-sections-on-off-and-who-sees-what.md` |
| AH-013 | 1 | M2 | Chat backend with a provider-agnostic AI adapter and permission-filtered tools | AH-006 | AH-PERM-07, AH-PERM-08, AH-CHAT-02, AH-CHAT-04, AH-CHAT-10, AH-CHAT-12, AH-PAN-05, AH-NFR-04 | `AH-013-chat-backend-with-a-provider-agnostic-ai-adapter.md` |
| AH-014 | 1 | M2 | Confirm-before-execute: AI actions and confirm cards | AH-013 | AH-CHAT-03, AH-CHAT-10 | `AH-014-confirm-before-execute-ai-actions-and-confirm-ca.md` |
| AH-015 | 1 | M2 | Chat-first UI: home chat, inline cards, chips | AH-010, AH-014 | AH-CHAT-01, AH-CHAT-12 | `AH-015-chat-first-ui-home-chat-inline-cards-chips.md` |
| AH-016 | 1 | M2 | Household memory facts with pgvector retrieval | AH-013 | AH-PERM-08, AH-CHAT-08, AH-CHAT-09 | `AH-016-household-memory-facts-with-pgvector-retrieval.md` |
| AH-017 | 1 | M2 | Voice input and spoken replies | AH-015 | AH-CHAT-05, AH-CHAT-06, AH-CHAT-07, AH-NFR-09 | `AH-017-voice-input-and-spoken-replies.md` |
| AH-018 | 1 | M2 | AI cost guardrails and usage metering | AH-013 | AH-CHAT-04, AH-PHOTO-02, AH-PHOTO-14, AH-NFR-07 | `AH-018-ai-cost-guardrails-and-usage-metering.md` |
| AH-019 | 1 | M3 | Recipes: library and AI-created recipes, always rule-checked | AH-009, AH-013 | AH-MEAL-01, AH-MEAL-02 | `AH-019-recipes-library-and-ai-created-recipes-always-ru.md` |
| AH-020 | 1 | M3 | Monthly meal plan generation with validate and repair loop | AH-019 | AH-DIET-09, AH-MEAL-03, AH-MEAL-04, AH-MEAL-05, AH-MEAL-06, AH-NFR-05 | `AH-020-monthly-meal-plan-generation-with-validate-and-r.md` |
| AH-021 | 1 | M3 | Edit the plan by chat: swap, lock, per-member variations | AH-020 | AH-MEAL-06, AH-MEAL-07 | `AH-021-edit-the-plan-by-chat-swap-lock-per-member-varia.md` |
| AH-022 | 1 | M3 | Dated diet changes ("starting keto next month") | AH-021 | AH-DIET-12, AH-MEAL-08 | `AH-022-dated-diet-changes-starting-keto-next-month.md` |
| AH-023 | 1 | M3 | Meals screens: month, week, day, recipe card | AH-020, AH-010 | AH-MEAL-01, AH-MEAL-09 | `AH-023-meals-screens-month-week-day-recipe-card.md` |
| AH-024 | 1 | M4 | Pantry items and the stock ledger | AH-002, AH-007 | AH-PAN-01, AH-PAN-02, AH-PAN-07, AH-PAN-08 | `AH-024-pantry-items-and-the-stock-ledger.md` |
| AH-025 | 1 | M4 | Auto-deduct from cooked meals | AH-024, AH-020 | AH-MEAL-10, AH-PAN-03 | `AH-025-auto-deduct-from-cooked-meals.md` |
| AH-026 | 1 | M4 | Photo stock-taking: sessions, temporary photo storage and retention | AH-024, AH-013 | AH-PHOTO-01, AH-PHOTO-02, AH-PHOTO-11, AH-PHOTO-12, AH-NFR-03 | `AH-026-photo-stock-taking-sessions-temporary-photo-stor.md` |
| AH-027 | 1 | M4 | Photo stock-taking: AI vision detection and catalogue matching | AH-026, AH-007 | AH-PHOTO-03, AH-PHOTO-04, AH-PHOTO-05, AH-PHOTO-06, AH-PHOTO-14, AH-NFR-05 | `AH-027-photo-stock-taking-ai-vision-detection-and-catal.md` |
| AH-028 | 1 | M4 | Photo stock-taking: review list, confirm, edit, add, then save (never auto-save) | AH-027 | AH-PAN-07, AH-PHOTO-06, AH-PHOTO-08, AH-PHOTO-09, AH-PHOTO-10 | `AH-028-photo-stock-taking-review-list-confirm-edit-add.md` |
| AH-029 | 1 | M4 | Photo stock-taking screens and the pantry set-up step in onboarding | AH-028, AH-011, AH-015 | AH-HH-07, AH-PERM-11, AH-PHOTO-01, AH-PHOTO-08, AH-PHOTO-13 | `AH-029-photo-stock-taking-screens-and-the-pantry-set-up.md` |
| AH-030 | 1 | M4 | Monthly stock check: photo first, with voice and tick-list | AH-024, AH-028, AH-027 | AH-PAN-06, AH-PHOTO-07 | `AH-030-monthly-stock-check-photo-first-with-voice-and-t.md` |
| AH-031 | 1 | M4 | Pantry screen, manual add and "do we have X?" | AH-024, AH-029, AH-015 | AH-PAN-04, AH-PAN-05 | `AH-031-pantry-screen-manual-add-and-do-we-have-x.md` |
| AH-032 | 1 | M5 | List builder: meat, monthly and four weekly lists, all through the AllergenGuard | AH-009, AH-020, AH-024 | AH-DIET-05, AH-DIET-07, AH-DIET-08, AH-DIET-09, AH-DIET-11, AH-SHOP-01, AH-SHOP-02 | `AH-032-list-builder-meat-monthly-and-four-weekly-lists.md` |
| AH-033 | 1 | M5 | Weekly "check these are finished or running low" section | AH-032 | AH-PAN-08, AH-SHOP-03 | `AH-033-weekly-check-these-are-finished-or-running-low-s.md` |
| AH-034 | 1 | M5 | Live shared list and shop mode | AH-032, AH-015 | AH-SHOP-04, AH-NFR-06 | `AH-034-live-shared-list-and-shop-mode.md` |
| AH-035 | 1 | M5 | Mark bought: restock the pantry from the shopping list (manual fallback, no slip needed) | AH-032, AH-024 | AH-SHOP-05, AH-SHOP-06, AH-SHOP-08 | `AH-035-mark-bought-restock-the-pantry-from-the-shopping.md` |
| AH-036 | 1 | M5 | Notifications, weekly shop reminder and Sixty60 or WhatsApp share | AH-032 | AH-PERM-09, AH-SHOP-07, AH-TODAY-03, AH-TODAY-04, AH-TODAY-05 | `AH-036-notifications-weekly-shop-reminder-and-sixty60-o.md` |
| AH-037 | 1 | M5 | Shopping screens | AH-034, AH-035 | AH-SHOP-09 | `AH-037-shopping-screens.md` |
| AH-038 | 1 | M6 | Today screen (Drop 1) | AH-023, AH-031, AH-037 | AH-PAN-08, AH-TODAY-01 | `AH-038-today-screen-drop-1.md` |
| AH-039 | 1 | M6 | Empty states and brand-new household pass | AH-038 | AH-HH-07 | `AH-039-empty-states-and-brand-new-household-pass.md` |
| AH-040 | 1 | M6 | POPIA: privacy notice, consents, export and delete | AH-039 | AH-DIET-02, AH-PHOTO-11, AH-PRIV-01, AH-PRIV-02, AH-PRIV-03, AH-PRIV-04, AH-PRIV-05, AH-PRIV-06, AH-PRIV-08, AH-SLIP-09, AH-NFR-01 | `AH-040-popia-privacy-notice-consents-export-and-delete.md` |
| AH-041 | 1 | M6 | Drop 1 release: TestFlight, Play internal testing, web build | AH-040 | AH-PRIV-07, AH-NFR-11, AH-NFR-13 | `AH-041-drop-1-release-testflight-play-internal-testing.md` |
| AH-042 | 2 | M7 | Slip upload, storage and extraction to staged lines | AH-041, AH-013 | AH-SLIP-01, AH-SLIP-02, AH-SLIP-09 | `AH-042-slip-upload-storage-and-extraction-to-staged-lin.md` |
| AH-043 | 2 | M7 | Product matching and price history | AH-042 | AH-SLIP-03, AH-SLIP-06, AH-SLIP-07 | `AH-043-product-matching-and-price-history.md` |
| AH-044 | 2 | M7 | Confirm a slip: pantry stock, prices and (if on) grocery spend | AH-043, AH-024 | AH-SLIP-04, AH-SLIP-05 | `AH-044-confirm-a-slip-pantry-stock-prices-and-if-on-gro.md` |
| AH-045 | 2 | M7 | Slip scan screens | AH-044, AH-015 | AH-SLIP-08 | `AH-045-slip-scan-screens.md` |
| AH-046 | 2 | M8 | Budget template set up by chat | AH-014, AH-005, AH-041 | AH-BUD-01 | `AH-046-budget-template-set-up-by-chat.md` |
| AH-047 | 2 | M8 | Change allocations by asking, with confirm and undo | AH-046 | AH-BUD-02 | `AH-047-change-allocations-by-asking-with-confirm-and-un.md` |
| AH-048 | 2 | M8 | Grocery actuals, meal plan cost cap and budget nudges | AH-047, AH-044, AH-036 | AH-MEAL-11, AH-SHOP-08, AH-BUD-03, AH-BUD-04, AH-BUD-05 | `AH-048-grocery-actuals-meal-plan-cost-cap-and-budget-nu.md` |
| AH-049 | 2 | M8 | Budget screen | AH-047, AH-010 | AH-BUD-06 | `AH-049-budget-screen.md` |
| AH-050 | 2 | M9 | Drop 2 release: budget cards on Today, slips and budget switched on, beta update | AH-049, AH-045, AH-048 | AH-PERM-01, AH-TODAY-02, AH-BUD-07 | `AH-050-drop-2-release-budget-cards-on-today-slips-and-b.md` |
| AH-051 | 2 | M9 | Bring your ChatGPT history (optional) | AH-041 | AH-CHAT-11 | `AH-051-bring-your-chatgpt-history-optional.md` |
