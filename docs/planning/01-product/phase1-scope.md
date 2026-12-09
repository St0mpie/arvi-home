# Phase 1 scope: Feed the family (adult app)

Status: v0.2 summary, approved 26 Nov 2026. Applies decisions D-001 to D-016 (`decisions-log.md`). **The full requirements, with IDs, are in `scope.md` (Scope v1.0).**

## Goal

Replace the founding household's ChatGPT routine and give every adult in the house a quick look at meals, stock and lists. Share it with about 6 households for testing; start the kids' app while they test.

## Build order: two drops

| | Drop 1: Meals, Pantry and Shopping | Drop 2: Slips and Budget |
| --- | --- | --- |
| Contents | Adult sign-in (Logto), household, kids by name only, roles, permissions and feature flags, chat and voice, strict diet rules and allergens, monthly meal plan, pantry with **photo stock-taking** and the monthly check, shopping lists with the running-low check and **mark bought**, Today, POPIA, beta release | Slip scanning, price history from slips, basic budget (template by chat), change allocations by asking, grocery budget and nudges, grocery money on Today, beta update |
| Tasks | AH-001 to AH-041 (41 tasks) | AH-042 to AH-051 (10 tasks) |
| Testing | Alpha with the founding household at about build week 7 (meals); Drop 1 beta with about six households at about build week 13 to 14 | About build week 17 to 19 |

Slips and Budget are seeded as unavailable until Drop 2 and are hidden from everyone while unavailable.

### Do we still need slips to restock the pantry in Drop 1?

No. Slips were the only way stock went up. Drop 1 has three ways (D-015): photo stock-taking (the review list shows what increased), **mark bought** on the shopping list ("I'm home: add what I bought", quantity editable, optional price), and manual or voice adjustments ("we bought 2 kg of rice"). In Drop 2 a slip reconciles items already marked bought, so stock is never counted twice. Prices in Drop 1 come from the optional price typed when marking an item bought.

## In scope

| Module | What Phase 1 includes |
| --- | --- |
| **Sign-in and household (Drop 1)** | Adults sign in with Logto (shared Arvi auth, email or phone, nothing else collected); a household with members: owners, adults and kids; **kids are a name only, with no login, invite, email or phone**; invite adults by link or QR; exactly one primary owner; several owners allowed; per-household feature flags; per-member feature permissions set by owners; enforced on every endpoint and in every AI tool |
| **Chat and voice (Drop 1)** | Chat-first home; voice input (en-ZA, on-device first), push-to-talk and hands-free; spoken replies optional (off by default); inline cards; confirm-before-execute for every AI change; shared household memory |
| **Diet rules and allergens (Drop 1)** | Strict rules per member: allergies, does-not-eat, lifestyle (halaal, vegetarian, etc.); allergen tags on ingredients and products with `contains` and `may_contain`; rules engine and AllergenGuard in code; health-data consent |
| **Meals (Drop 1)** | Recipes; monthly plan (breakfast, lunch, dinner, snacks as chosen); one shared meal per slot with per-member portions and swaps; validate-and-repair loop; edit by chat; dated diet changes ("keto from 1 January") |
| **Pantry (Drop 1)** | Items by place; stock ledger; auto-deduct when meals are cooked; **photo stock-taking** for pantry set-up and the monthly check (review list, never auto-save, photos deleted after processing); voice and tick-list alternatives; manual add; "do we have X?" from anywhere |
| **Shopping (Drop 1)** | Meat list, monthly bulk list, four weekly fresh lists, extras; built from the plan minus stock; every item through the AllergenGuard; weekly "check these are finished or running low" section; live shared list and shop mode; **mark bought** restocks the pantry; weekly reminder; copy for Sixty60 and share to WhatsApp |
| **Today (Drop 1)** | Today's meals, this week's shop and running-low items, low stock, stock check due, pending confirms |
| **POPIA and release (Drop 1)** | Privacy notice, consents (health data, children's data, images), export, delete household, data minimisation; TestFlight, Play internal testing, web build |
| **Slips (Drop 2)** | Photo or PDF slips; line extraction; sum check; product matching that learns; price history; confirm adds stock and grocery spend; reconciles with mark bought |
| **Budget, basic (Drop 2)** | Simple template set up by chat; owners only by default; change allocations by asking, with confirm and undo; grocery actuals from slips; meal plan cost cap; nudges; grocery money on Today |

## Out of scope for Phase 1

| Item | Moves to | Why |
| --- | --- | --- |
| Kids' app, kid logins, kid invites | Phase 2 | D-004, D-009 |
| Chores and rewards | Phase 2 | Lives in the kids' app |
| Calendar, recurring events, fetch reminders, calendar sync | Phase 2 | Goes with the kids' app |
| Helper role | Phase 2 | Not needed for the beta households |
| Budget upload (PDF, Excel, photo) | Phase 3 | Template by chat is enough for the beta |
| Expenses beyond groceries, savings goals, documents vault | Phase 3 | Money and paperwork phase |
| Calorie targets and coaching | Phase 3 | Nutrition data and health liability; dated diet profiles stay in Phase 1 |
| Offline shop mode | Later | Online-first like Tradesman; show a clear no-connection banner |
| Keeping shelf photos for later use or training | Not planned | D-016 |
| "Rather not" soft rules | Not planned | D-001 |
| Retailer ordering integrations | Later | No public Sixty60 API; copy and share instead |
| Social login, extra profile fields | Not planned | D-012 minimal data |
| Multi-currency | Not planned | ZAR only (global later) |

## Photo stock-taking in brief (D-011)

Photograph each shelf of the pantry, fridge and freezer. AI vision returns proposed items with a name, estimated quantity or size, category and confidence. The member confirms, edits, rejects or adds items on a review list, and only then is anything saved. Used for first-time pantry set-up in onboarding, and for the monthly check, where it compares with current stock and shows only what changed or ran low. Limits the design handles: hidden items, opaque or decanted containers, unreadable labels, several photos per area, low-confidence items flagged, allergen tags applied after matching (unknown allergen information is held). Full design: `05-ai/photo-stock-taking.md`.

## Concept screens versus Phase 1

The concept PDF (`../design/`) shows Phase 2 and 3 items and an older phase split. Where they differ, this file wins:

- Today: do not build the fetch times, chores or warranty cards; the grocery card arrives in Drop 2.
- Family: every rule chip is a strict rule; no "Prefers" or "Rather not" chips; kids show a name and rules only.
- Pantry: the stock check is monthly and photo-first; the concept has no photo screens, so design them in the same style.
- Budget and Slip scan: Drop 2; no upload button in Phase 1.
- Sidebar: Phase 2 and 3 sections are not shown at all in Phase 1 builds; Slips and Budget appear only when Drop 2 switches them on.
- `page-15-phases-overview-outdated.png` shows the old phases; ignore it.

## Effort (estimate)

About 88 build days with Claude on the Tradesman platform patterns, in two drops:

| Drop | Build days | Build weeks | Notes |
| --- | --- | --- | --- |
| Drop 1 | about 66 | 13 to 14 | Includes about 13 days for photo stock-taking and 2 for mark bought; about 1 day saved by dropping kid invites |
| Drop 2 | about 22 | 4 to 5 | Slips 8, budget 12, release and Today 2 |
| Total | about 88 | 17 to 19 | Calendar time will be longer alongside day jobs |

## POPIA

- Minimal data (D-012): adults give a name and an email or phone. Kids are a name only.
- Health data: allergies and diet profiles are special personal information. Record consent (`consent_record`, purpose `health_data`) before storing them; an owner or adult gives it for kids.
- Shelf photos (and later slips): may show people, labels or documents. Consent purpose `images`; temporary, encrypted, deleted after processing by default (D-016); never used for training or analytics.
- Voice: audio is never stored; transcripts are stored as messages.
- Export and delete-household are in Drop 1. Hosting in AWS af-south-1 (Cape Town) on the shared Arvi account. Logto Cloud region and cross-border transfer to be confirmed (T-17).
- Privacy notice drafted for Jeandre's review before beta. This plan is not legal advice.

## Success measures for the beta (before public launch)

| Measure | Target |
| --- | --- |
| Households active every week | All beta households, 4 weeks running |
| Both adults active | In most households |
| Allergen or rule breaches shown in a plan or list | Zero |
| Photo set-up accepted with 10 or fewer corrections | Most households' first pantry set-up |
| "Do we have X?" answered correctly | 90% in spot checks |
| AI cost per household | R30 a month or less |
| Slip lines read correctly (Drop 2) | 95% after the first month |
