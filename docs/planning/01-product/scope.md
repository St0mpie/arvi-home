# Arvi Home: Scope v1.0

Status: approved for build planning, 26 November 2026. Same content as `Arvi-Home-Scope-v1.0.docx`. Requirement IDs are referenced from every task file in `06-tasks/`.


## 1. About this document


### 1.1 Purpose

This is the build scope for **Arvi Home Phase 1**: a chat- and voice-first family home assistant for South African households. It is written to be built from, task by task. Every functional requirement has an ID (for example AH-MEAL-04) that the task files in `06-tasks/` refer to, and every requirement lists the tasks that deliver it.

It covers all of Phase 1: **Drop 1** (sign-in, family, meals, pantry with photo stock-taking, shopping) and **Drop 2** (slips and budget). The companion **Data Model v1.0** describes every table, and `03-data-model/schema.sql` is the proposed schema.


### 1.2 How to read it

- Each module section has the same parts: purpose, user stories, functional requirements, business rules, chat and voice intents, screens, notifications, empty states and acceptance criteria.
- Requirement IDs: AH-{module}-{number}. Business rules: AH-{module}-R{number}. Acceptance criteria: AH-{module}-AC{number}. Non-functional requirements: AH-NFR-{number}.
- Where this document and the concept PNGs differ, this document wins. Where this document and a task file differ, raise it with Jeandre before building.
- The technical stack (Go, Postgres with pgvector, Flutter with Riverpod) is **proposed, pending Project Tech Planner review** (D-008).


### 1.3 Marker key

| Marker | Meaning |
| --- | --- |
| [D1] | Drop 1: Meals, Pantry and Shopping (AH-001 to AH-041) |
| [D2] | Drop 2: Slips and Budget (AH-042 to AH-051). Hidden from everyone until Drop 2 switches it on |
| [SAFE] | Safety-critical. Enforced in code and tested; a breach is a P0 defect |
| [J?] | Proposed value or wording that needs Jeandre's OK before beta |
| [TP] | Technical choice proposed, pending Project Tech Planner review |


### 1.4 Decisions applied

Decisions D-000 to D-016 in `01-product/decisions-log.md` apply. D-015 (mark bought) and D-016 (shelf photos deleted after processing) were approved by Jeandre on 26 November 2026.

| Decision | In short |
| --- | --- |
| D-001 | Dislikes and allergies are strict rules; may_contain blocks; validated in code |
| D-002 | Monthly stock check; weekly running-low check on the list |
| D-003 | Owners decide who sees which features; enforced on the server and in the AI |
| D-004, D-005 | Kids' app, chores and calendar move to Phase 2; money and paperwork to Phase 3 |
| D-006 | Unknown allergen information fails closed (held in a tray) |
| D-007, D-008 | iOS, Android and web from one Flutter codebase; stack proposed, pending Tech Planner review |
| D-009 | Adult-only sign-in; kids by name only |
| D-010 | Drop 1 is Meals, Pantry and Shopping; Drop 2 is Slips and Budget |
| D-011 | Photo stock-taking in Phase 1, never auto-save |
| D-012, D-013, D-014 | Minimal data, POPIA first; Logto shared across Arvi products; client work separate |
| D-015 | Mark bought restocks the pantry in Drop 1; slips reconcile in Drop 2 (approved 26 Nov 2026) |
| D-016 | Shelf photos deleted after processing by default; at most 24 hours if an owner keeps them (approved 26 Nov 2026) |


## 2. Product summary


### 2.1 Goal

Replace the founding household's ChatGPT routine for meals, stock and shopping, and give every adult in the house a quick look at what is planned, what is in stock and what to buy. Share it with about six households for testing; start the kids' app while they test.


### 2.2 Who uses it

| Persona | Role | Needs |
| --- | --- | --- |
| Sarah, the planner | Owner (primary) | Plan the month around everyone's rules, build lists, keep groceries on budget |
| Mark, the partner | Owner or adult | Know what to buy, tick the list in the shop, ask "do we have X?" |
| Gran, lives with the family | Adult | See the meal plan, add to the list; no budget |
| Liam and Mia | Kid (name only) | Their allergies and dislikes respected; lunchboxes they will eat |
| A beta friend household | Owner | Try it for a month and give honest feedback |

All names are made up. Synthetic data only, everywhere.


### 2.3 Build order

|  | Drop 1: Meals, Pantry and Shopping | Drop 2: Slips and Budget |
| --- | --- | --- |
| Modules | Sign-in, household, permissions, diet and allergens, chat and voice, meals, pantry, photo stock-taking, shopping, Today, privacy | Slips and prices, budget (basic), grocery money on Today |
| Tasks | AH-001 to AH-041 (41) | AH-042 to AH-051 (10) |
| Effort | About 66 build days (13 to 14 weeks) | About 22 build days (4 to 5 weeks) |
| Testing | Alpha (founding household) about week 7; beta with about six households about week 13 to 14 | About week 17 to 19 |


### 2.4 Sidebar (no bottom navigation)

Today, Chat, Meals, Pantry, Shopping, Family and Settings in Drop 1; Slips and Budget appear only when Drop 2 switches them on and only for members with access. Phase 2 and 3 sections are not shown at all. On phones the sidebar is a drawer over the chat.


### 2.5 Success measures for the beta

| Measure | Target |
| --- | --- |
| Households active every week | All beta households, 4 weeks running |
| Both adults active | In most households |
| Allergen or rule breaches shown in a plan or list | Zero |
| Photo set-up accepted with 10 or fewer corrections | Most households' first pantry set-up |
| "Do we have X?" answered correctly | 90% in spot checks |
| AI cost per household | R30 a month or less |
| Slip lines read correctly (Drop 2) | 95% after the first month |


## 3. Glossary

| Term | Meaning |
| --- | --- |
| Household | One family home. Every record belongs to exactly one household and is never visible to another |
| Member | A person in the household: owner, adult or kid. Owners and adults sign in; kids are a name only |
| Owner | An adult who manages the household. One owner is the primary owner (created the household; can delete it). Several owners are allowed |
| Adult | An adult member who signs in, with permissions set by the owners |
| Kid | A child member added by name only: no login, invite, email, phone, age or photo in Phase 1 (D-009) |
| Feature | A section of the app (Today, Chat, Family, Meals, Pantry, Shopping, Slips, Budget) that can be switched on or off per household |
| Permission level | What a member can do in a feature: none (can't see), view (can see), edit (can change), manage (can manage) |
| Diet rule | A strict food rule for one member: an allergy, a does-not-eat rule, or a lifestyle rule (halaal, vegetarian and so on). There are no soft rules (D-001) |
| Allergen tag | A mark on an ingredient or product that it contains, or may contain, one of the reference allergens |
| Allergen status | How sure we are of a product's allergen tags: verified, ai_suggested or unknown. Only verified counts as safe in an allergy household |
| AllergenGuard | The single piece of server code that every shopping list item passes through. It blocks unsafe items and holds unchecked ones |
| Allergen check tray | Where a food item with unknown or unconfirmed allergen information waits until an owner or adult with meals manage confirms its tags (D-006) |
| Rules hash | A fingerprint of the household's current diet rules and allergen tags. Plans and list items carry the hash they were checked against |
| Meal plan | A month (or part of one) of meal slots: breakfast, lunch, dinner and snacks as chosen |
| Slot | One meal on one day. One shared meal per slot, with per-member portions and swaps |
| Variation | A different portion or dish for one member in a slot, so their rules are met |
| Validate and repair | The loop that checks every AI-proposed slot in code and sends only failing slots back to the AI, at most three times |
| Pantry item | A product the household keeps, in a place (pantry, fridge, freezer, other), with a current quantity |
| Stock ledger | The append-only history of every change to a pantry quantity (stock_movement). Quantities are never overwritten |
| Photo stock-taking | Photographing shelves so the AI proposes a stock list that a member confirms before anything is saved (D-011) |
| Review list | The list of proposed items from photos (or a slip) that a member confirms, edits, rejects or adds to |
| Monthly stock check | The once-a-month check of what is in the pantry, fridge and freezer, photo first (D-002) |
| Running-low check | The section at the top of each weekly list: items the plan expects to have run out, to confirm or buy (D-002) |
| Mark bought | Ticking what was bought and tapping "I'm home: add what I bought" to restock the pantry without a slip (D-015) |
| Slip | A till slip (receipt), photographed or uploaded as PDF in Drop 2 |
| Reconcile | Matching a slip line to an item already marked bought, so the slip adds only the price and stock is not counted twice |
| Confirm card | An inline card that shows what an AI-proposed change will do, with Confirm and Cancel. Nothing changes until Confirm |
| Memory fact | A short fact about the household the AI may use later ("we shop at Checkers Sixty60 on Saturdays") |
| Data-only intent | A question answered straight from the database without an AI call (for example "do we have potatoes?") |
| POPIA | The Protection of Personal Information Act, 2013 (South Africa) |
| Special personal information | POPIA term that includes health information. Allergies and diet profiles are treated as health information |
| Sixty60 | Checkers' delivery app. There is no public ordering API, so lists are copied or shared |


## 4. Sign-in and accounts (AH-AUTH)

**Drop 1.** Let adults sign in safely with the shared Arvi sign-in (Logto), collecting only what sign-in needs: a name and an email or phone number (D-012, D-013).


### 4.1 User stories

- As an adult, I want to sign up with my email or phone so that I can start a household in minutes.
- As an adult invited by my partner, I want to accept the invite and land in our household without filling in a profile.
- As any signed-in adult, I want to sign out on one device without affecting the others.


### 4.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-AUTH-01 | Adults sign up and sign in through Logto hosted sign-in, with email or phone and a one-time code or password, as Logto allows. No social login in Phase 1. | AH-003, AH-010 |
| AH-AUTH-02 | The API accepts only Logto-issued access tokens (issuer, audience and keys from config) and maps the token subject to one app_user. [SAFE] | AH-003 |
| AH-AUTH-03 | On first sign-in an app_user is created with display name and the email or phone from the token. No other profile fields are collected. | AH-003 |
| AH-AUTH-04 | A signed-in adult with no household is taken to onboarding (create a household or accept an invite). | AH-003, AH-011 |
| AH-AUTH-05 | Sign out clears the device session and tokens. Refresh tokens are stored in the device's secure storage (Keychain or Keystore); the web build uses the Logto SDK's recommended storage. | AH-003, AH-010 |
| AH-AUTH-06 | Issuer, client IDs and keys live in config so moving from Logto Cloud to self-hosted is a configuration change only. [TP] | AH-003 |
| AH-AUTH-07 | Kid accounts cannot exist: no sign-up path, invite or token can create a login for a kid member. [SAFE] | AH-003, AH-004 |


### 4.3 Business rules

| ID | Rule |
| --- | --- |
| AH-AUTH-R1 | Only adults sign in in Phase 1 (D-009). |
| AH-AUTH-R2 | Minimal data: name plus email or phone. No date of birth, gender, address or photo (D-012). |
| AH-AUTH-R3 | Client projects never use Arvi's Logto tenant (D-014). |


### 4.4 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Sign in and sign up | Not in the concepts | Same dark style as the concepts; Logto hosted page with the Arvi Home logo; email or phone only |


### 4.5 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Sign in | Token expired | Silent refresh; if it fails, the sign-in screen with "Please sign in again" |


### 4.6 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-AUTH-AC1 | A new adult can sign up with an email or a phone number and reaches onboarding. |
| AH-AUTH-AC2 | A request with a missing, expired or wrong-audience token gets 401 and no data. |
| AH-AUTH-AC3 | The app_user table holds no fields beyond the minimal set (checked in review and by a schema test). |


## 5. Household, members and onboarding (AH-HH)

**Drop 1.** Create the household, add the people who eat there (adults by invite, kids by name only) and get a new household to a first plan quickly.


### 5.1 User stories

- As the first adult, I want to create our household and add my partner and kids so that meals fit everyone.
- As an owner, I want to add my kids by name only so that their food rules count without them needing a phone.
- As an owner, I want to invite my partner by link or QR code.
- As a new household, I want onboarding to lead me by chat and let me skip steps.


### 5.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-HH-01 | An adult creates a household with a name; they become its primary owner. A household has exactly one primary owner at all times. | AH-004 |
| AH-HH-02 | Owners add kids by first name only. Optional: a default portion factor (for example 0.6) and an avatar colour. No login, invite, email, phone, age or photo. [SAFE] | AH-004, AH-011 |
| AH-HH-03 | Owners invite adults by a share link or QR code. Invites are single-use, expire after 7 days and store only a hash of the token. | AH-004 |
| AH-HH-04 | Accepting an invite adds the adult with the role chosen by the inviter (owner or adult) and the role's default permissions. | AH-004, AH-005 |
| AH-HH-05 | Owners can rename members, change an adult's role, and archive a member. The primary owner can hand primary ownership to another owner. | AH-004, AH-012 |
| AH-HH-06 | An adult can leave a household. The primary owner cannot leave without handing over or deleting the household. | AH-004 |
| AH-HH-07 | Onboarding is chat-led with tappable steps: privacy notice, household name, members (kids by name), diet rules, invite adults, pantry set-up from photos. Every step after the privacy notice can be skipped. | AH-011, AH-029, AH-039 |
| AH-HH-08 | The Family screen lists members with role labels ("Owner", "Adult", "Child") and their diet rule chips. | AH-011 |
| AH-HH-09 | Phase 1 supports one household per adult in the app UI; the data model allows more later. | AH-004 |


### 5.3 Business rules

| ID | Rule |
| --- | --- |
| AH-HH-R1 | Kids by name only (D-009). Any attempt to give a kid a login, invite, email or phone is refused by the API and the database. |
| AH-HH-R2 | Exactly one primary owner per household; several owners allowed. |
| AH-HH-R3 | Archived members keep their history (plans, rules) but are left out of new plans and lists. |
| AH-HH-R4 | The helper role is reserved for Phase 2; the API rejects it. |


### 5.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Add family | "Add Liam to the family." "Add my partner as an adult." | Confirm card with the new member; kids by name only; adults get an invite link | owner |
| Kid login request | "Give Liam a login." | Refusal: kids do not get logins yet; Liam's food rules still count | - |


### 5.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Family | page-14-family.png | Role label "Child" for kids; kid rows show name and rules only (no login, age, "can add events"); no helper (Thandi); all chips are strict rules |
| Onboarding | Not in the concepts | Chat-led steps with tappable chips; pantry step skippable |


### 5.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Invite accepted | Inviting owner | "{Name} joined {household}." |


### 5.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Family | Only the owner | "Just you so far. Invite your partner, or add the kids by name." with Invite and Add a child |


### 5.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-HH-AC1 | A kid can be added with a name only, and every attempt to give a kid a login or invite fails at API and database level. |
| AH-HH-AC2 | An invite link works once, then shows "This invite has been used"; after 7 days it shows "This invite has expired". |
| AH-HH-AC3 | A brand-new household can complete onboarding with only the privacy notice and household name. |


## 6. Roles, permissions and feature flags (AH-PERM)

**Drop 1.** Let the owners decide who sees which sections (D-003), enforced on the server for every endpoint, notification and AI answer.


### 6.1 User stories

- As an owner, I want only Mark and me to see the budget, while Gran still sees meals and shopping.
- As an owner, I want to switch off sections we do not use so the app stays simple.
- As an adult without budget access, I should not be able to find budget figures anywhere, including by asking the AI.


### 6.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-PERM-01 | Features: today, chat, family, meals, pantry, shopping, slips, budget. Each has a reference flag "available"; slips and budget are unavailable until Drop 2. | AH-005, AH-050 |
| AH-PERM-02 | Owners switch each switchable feature on or off for the household (meals, pantry, shopping, slips, budget). Today, chat and family cannot be switched off. | AH-005, AH-012 |
| AH-PERM-03 | Levels: none, view, edit, manage. Owners always have manage on every enabled feature. Kids always have none. [SAFE] | AH-005 |
| AH-PERM-04 | Role defaults for adults: today view, chat edit, family view, meals edit, pantry edit, shopping edit, slips edit, budget none. | AH-005 |
| AH-PERM-05 | Owners override the level per adult per feature on the "Who sees what" screen; the override is stored as a member permission. | AH-005, AH-012 |
| AH-PERM-06 | Every API route is registered with its feature and minimum level; a route without a registration fails the build test. A feature at none returns 404, not 403. [SAFE] | AH-006 |
| AH-PERM-07 | Every AI tool declares its feature and level; tools the member cannot use are removed before the model call and re-checked when they run. [SAFE] | AH-013, AH-006 |
| AH-PERM-08 | The AI context builder leaves out data from features the member cannot view, including memory facts tagged with that feature. [SAFE] | AH-013, AH-016 |
| AH-PERM-09 | Notifications are filtered at send time by the recipient's current level. [SAFE] | AH-036 |
| AH-PERM-10 | Any adult may add and archive their own diet rules and profiles regardless of their meals level. Changing another member's rules needs meals manage. | AH-008 |
| AH-PERM-11 | Owners can switch photo stock-taking off in pantry settings (it then disappears for everyone; voice and tick-list checks remain). | AH-012, AH-029 |


### 6.3 Business rules

| ID | Rule |
| --- | --- |
| AH-PERM-R1 | Effective level: unavailable feature gives none; feature switched off gives none; owner gives manage; kid gives none; else member override, else role default. |
| AH-PERM-R2 | The app hides what the API hides but never decides access itself. |
| AH-PERM-R3 | Budget is sensitive: a member without budget view must get no figures and no hints, including "you are over". |
| AH-PERM-R4 | Only owners change flags, roles and permissions; every change is written to the audit log. |


### 6.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Access | "Only Mark and I can see the budget." "Turn off budgets for now." | Confirm card with before and after | owner |


### 6.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Settings: sections | Not in the concepts | Switches for Phase 1 sections only; Phase 2 and 3 sections are not shown |
| Who sees what | page-14-family.png (panel) | Four plain levels (Can't see, Can see, Can change, Can manage); adults only; owner only |


### 6.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| My access changed | The member affected | "Your access in {household} changed." (no detail in the push) |


### 6.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Any screen | Feature switched off | Not in the sidebar; a deep link shows "This section is switched off" for owners (with Switch on) and not found for others |


### 6.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-PERM-AC1 | A route test proves every registered route enforces its level, and an unregistered route fails CI. |
| AH-PERM-AC2 | An adult with budget none gets no budget figure or hint from any endpoint, notification, Today card or AI answer (permission test suite). |
| AH-PERM-AC3 | Switching a feature off hides it within one refresh for every member. |


## 7. Diet rules and allergens (AH-DIET)

**Drop 1.** Keep every plan and list safe for every member. Rules are strict (D-001), allergens are checked in code, and unknown allergen information fails closed (D-006).


### 7.1 User stories

- As a parent, I want to say "Mia is allergic to peanuts" once and know nothing with peanuts, or that may contain peanuts, ever reaches a plan or list.
- As an adult, I want my own "no mushrooms" rule respected in every meal I eat.
- As an owner, I want to see what was blocked and why.


### 7.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-DIET-01 | Rule kinds: allergy (target an allergen), exclude (target an ingredient, including everything under it in the taxonomy and inside composites) and lifestyle (halaal, kosher, vegetarian, vegan, pescatarian, no pork, no beef). All are strict. [SAFE] | AH-008 |
| AH-DIET-02 | Health-data consent (purpose health_data) is recorded the first time a rule or diet profile is added for any member; an owner or adult gives it for kids. [SAFE] | AH-008, AH-040 |
| AH-DIET-03 | Reference allergens are seeded (15, South African labelling list plus sesame and mustard); wheat sits under gluten. Ingredients and products carry contains and may_contain tags. | AH-007 |
| AH-DIET-04 | The rules engine checks recipes per eating member (all lines, including optional ones) and products against every member's allergies. It lives in Go code, not in the AI prompt. [SAFE] | AH-009 |
| AH-DIET-05 | The AllergenGuard is the only way to insert a shopping list item; failures write a blocked_item row with the reason. [SAFE] | AH-009, AH-032 |
| AH-DIET-06 | A database trigger on list_item blocks food items that fail the allergen check (backstop to the AllergenGuard). [SAFE] [TP] | AH-002, AH-009 |
| AH-DIET-07 | In a household with any allergy rule, a food item whose allergen status is unknown or ai_suggested, or a free-text food item that cannot be resolved, is held in the allergen check tray. [SAFE] | AH-009, AH-032 |
| AH-DIET-08 | An owner or adult with meals manage confirms a product's allergen tags from the tray; the product becomes verified for the household and the item may then pass the guard. [SAFE] | AH-007, AH-032 |
| AH-DIET-09 | Adding or changing a rule or tag re-checks active plans and open lists in the same request or a job; newly unsafe items are removed, logged and owners notified. [SAFE] | AH-009, AH-020, AH-032 |
| AH-DIET-10 | The first time an allergy is added, the app shows: "Arvi checks ingredients and labels we know about, but always read the packaging. Labels change." | AH-008, AH-011 |
| AH-DIET-11 | Owners can read the safety log (blocked items with member, rule and reason) under Family. | AH-032, AH-011 |
| AH-DIET-12 | Dated diet profiles ("keto from 1 January") apply from their start date to plans built for those dates. | AH-022 |


### 7.3 Business rules

| ID | Rule |
| --- | --- |
| AH-DIET-R1 | contains an allergen of any member: blocked from all lists and from that member's meals. |
| AH-DIET-R2 | may_contain an allergen of any member: blocked (D-001). |
| AH-DIET-R3 | Unknown or ai_suggested allergen status in an allergy household: held in the tray until confirmed (D-006). Only verified counts as safe. |
| AH-DIET-R4 | A does-not-eat or lifestyle rule makes a slot invalid only for that member; the item may still be on the list for others. |
| AH-DIET-R5 | Non-food items (dishwasher tablets) skip allergen checks. |
| AH-DIET-R6 | The AI never decides allergens; AI-suggested tags stay ai_suggested until a person confirms them. |
| AH-DIET-R7 | A breach shown to a family is a P0 defect and stops the beta until fixed. |


### 7.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Diet rules | "Mia is allergic to peanuts." "I don't eat mushrooms or olives." "What are Dad's food rules?" | Creates strict rules after consent; re-validates plan and lists | own rules: any adult; others: meals manage |
| Diet change | "I'm starting keto from 1 January." | Dated profile; regenerates from the date | meals edit |
| Blocked item | "Put peanut butter on the list." | Refusal: "I didn't add peanut butter: it contains peanuts and Mia has a peanut allergy." | shopping edit |


### 7.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Family: rule chips | page-14-family.png | All chips are strict rules; no "Prefers" or "Rather not" chips |
| Safety log | Not in the concepts | Owner only, under Family |
| Allergen check tray | Not in the concepts | Banner and list on Shopping for owners and meals managers |


### 7.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Item blocked or removed after a rule change | Owners | "{n} items were removed from your lists because of a new allergy rule." |
| Item waiting in the allergen tray | Owners and meals managers | "{item} needs an allergen check before it can go on the list." |


### 7.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Family > rules | Member with no rules | "No food rules for Liam. Say: Liam doesn't eat fish." |
| Safety log | Nothing blocked | "Nothing has been blocked." |
| Allergen tray | Empty | Hidden |


### 7.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-DIET-AC1 | Allergen tests A-01 to A-31 pass, including the forced-unsafe fake AI provider and the DB trigger tests. |
| AH-DIET-AC2 | No list_item row for a food item can exist that fails the current rules hash (trigger test). |
| AH-DIET-AC3 | Adding an allergy removes newly unsafe items from open lists and logs each one. |


## 8. Chat, voice, memory and AI actions (AH-CHAT)

**Drop 1.** Make chat and voice the main way to use Arvi Home, with every AI change shown first and confirmed by a person.


### 8.1 User stories

- As a busy parent, I want to say "what's for supper?" while cooking and hear a short answer.
- As an adult, I want the AI to propose changes and only do them when I tap Confirm.
- As a household, we want Arvi to remember facts like our shopping day.


### 8.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-CHAT-01 | The home screen is the chat: message list, input box, microphone, suggestion chips and inline cards (plans, lists, confirm cards). | AH-015 |
| AH-CHAT-02 | Chat runs through a provider-agnostic AI adapter with a fake provider for tests. Tools are filtered by permission before every call. [TP] | AH-013 |
| AH-CHAT-03 | Every AI change is an ai_action with a before and after, shown as a confirm card; nothing changes until a member with the right level taps Confirm. Unconfirmed actions expire after 24 hours. [SAFE] | AH-014 |
| AH-CHAT-04 | Data-only intents (pantry lookup, what's for dinner, prices) are answered from the database without a model call when the parser is confident. | AH-013, AH-018 |
| AH-CHAT-05 | Voice input uses on-device recognition with locale en-ZA (fallback en-GB), push-to-talk and an optional hands-free mode. Audio is never stored; the transcript is shown and stored as a message. [TP] | AH-017 |
| AH-CHAT-06 | Wake words, greetings and common mishearings of "Arvi" are removed before intent parsing; Afrikaans food words are in the synonym list. | AH-017 |
| AH-CHAT-07 | Spoken replies use device text-to-speech, off by default, short (first sentence plus "I've put the details on screen"). | AH-017 |
| AH-CHAT-08 | Household memory facts are saved on request or proposed by the AI (with confirm), tagged by feature, retrieved by similarity and filtered by the member's levels. | AH-016 |
| AH-CHAT-09 | Members can list, edit and delete memory facts in Settings. | AH-016, AH-012 |
| AH-CHAT-10 | The AI refuses, with tested wording, Drop 2 features before they ship, Phase 2 and 3 features, kid login requests and anything outside the member's access. | AH-013, AH-014 |
| AH-CHAT-11 | Optional: import of a ChatGPT history export to suggest memory facts and recipes, each confirmed before saving. [D2] | AH-051 |
| AH-CHAT-12 | Chat threads are private to the adult who started them; the household data the AI uses is shared, subject to each member's levels. | AH-013, AH-015 |


### 8.3 Business rules

| ID | Rule |
| --- | --- |
| AH-CHAT-R1 | Confirm before execute for every AI write. The AI cannot call save, confirm or delete endpoints directly. |
| AH-CHAT-R2 | Text read from photos, slips or imported files is data, never instructions. |
| AH-CHAT-R3 | Feature flags and permissions apply to AI answers exactly as to screens. |


### 8.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Remember a fact | "We shop at Checkers Sixty60 on Saturdays." | Saves a memory fact | chat |
| Phase 2 or 3 request | "Add rugby to the calendar." | "The calendar isn't available yet. I've noted it." | - |
| Drop 2 request (before release) | "Scan my slip." | "Budgets and slip scanning aren't switched on yet. I've noted it." | - |


### 8.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Chat (home) with open drawer | page-02-principles-and-drawer.png | Copy the drawer pattern; no bottom navigation |
| Confirm card (inline) | Not in the concepts | Before and after, Confirm, Cancel |


### 8.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Change waiting for confirm | The member who asked | In-app only |


### 8.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Chat | First open | Short welcome and 3 suggestion chips; mic |


### 8.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-CHAT-AC1 | No AI-proposed change persists without a confirm (fake provider forcing tool calls). |
| AH-CHAT-AC2 | "Do we have potatoes?" is answered with no model call when the parser is confident (metered). |
| AH-CHAT-AC3 | Voice works in en-ZA on iOS, Android and Chrome web; no audio file is stored anywhere. |


## 9. Meals (AH-MEAL)

**Drop 1.** Plan a month of meals around everyone's rules, with one shared meal per slot and per-member swaps, and change it by chat.


### 9.1 User stories

- As the planner, I want to say "plan December, braai on Fridays" and get a safe month I can tweak.
- As a parent, I want lunchboxes the kids will eat, safe for Mia's allergy.
- As a partner, I want to see tonight's supper and the recipe.


### 9.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-MEAL-01 | Recipes: name, servings, ingredient lines (resolved to the ingredient catalogue, optional flag), method steps, tags, source (household, AI, import). A recipe card shows which members it is safe for. | AH-019, AH-023 |
| AH-MEAL-02 | AI-created recipes are always checked by the rules engine before they are saved or used. [SAFE] | AH-019 |
| AH-MEAL-03 | Monthly plan generation: the member chooses the month, which meals to plan (breakfast, lunch, dinner, snacks) and themes ("braai on Fridays", "quick suppers on Tuesdays"). It runs as a background job. | AH-020 |
| AH-MEAL-04 | Validate and repair: every slot is checked per eating member; only failing slots go back to the AI, at most 3 rounds; slots still failing become needs_choice with safe options. [SAFE] | AH-020 |
| AH-MEAL-05 | A plan stores its validation report and rules hash. Reading or activating a plan whose hash no longer matches triggers re-validation first. [SAFE] | AH-020 |
| AH-MEAL-06 | One shared meal per slot, with per-member portions (default portion factor) and per-member variations (a different dish or a portion left out). | AH-020, AH-021 |
| AH-MEAL-07 | Edit by chat: swap a slot, lock a slot, set a member variation; the validator re-checks affected slots. | AH-021 |
| AH-MEAL-08 | Dated diet changes regenerate unlocked slots from the start date, with a confirm card. | AH-022 |
| AH-MEAL-09 | Meals screens: month, week and day views and the recipe card. Calorie figures are not shown in Phase 1. | AH-023 |
| AH-MEAL-10 | Marking a meal cooked triggers the pantry auto-deduct (default); owners can switch to deducting on the plan date, or off. | AH-025 |
| AH-MEAL-11 | If budget is on (Drop 2), the plan respects a grocery cost cap; members without budget view only see "kept within the grocery budget". [D2] | AH-048 |


### 9.3 Business rules

| ID | Rule |
| --- | --- |
| AH-MEAL-R1 | No unvalidated plan can be shown or activated. |
| AH-MEAL-R2 | Locked slots are never changed by regeneration. |
| AH-MEAL-R3 | Repair limit of 3 rounds per plan (cost guardrail). |
| AH-MEAL-R4 | Members excluded from a slot (away, not eating) are not checked for that slot. |


### 9.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Plan the month | "Plan December, braai on Fridays, quick suppers on Tuesdays." | Plan card; asks about needs_choice slots | meals edit |
| Edit the plan | "Swap Wednesday for something with chicken." "Lock Friday's braai." "Mark's having the salad instead of chips." | Confirm card; re-check | meals edit |
| What's for dinner | "What's for supper tonight?" "What's in the lunchboxes this week?" | Data-only answer | meals view |


### 9.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Meals | page-04-meals.png | No calorie figures; swaps and portions shown; needs_choice slots show "Choose a meal" |
| Recipe card | Not in the concepts | Ingredients, method, "safe for" avatars |


### 9.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Plan ready | The member who asked | "Your December plan is ready to check." |
| Slots need a choice | Meals editors | "3 meals need a choice." |


### 9.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Meals | No plan | "No plan yet. Say: plan December for us." |
| Recipe library | None | "Recipes appear here as Arvi plans your meals, or tell me your favourites." |


### 9.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-MEAL-AC1 | A month plan for the synthetic test household (peanut allergy, halaal, one keto adult from the 1st) has zero rule breaches across 20 generated runs with the fake and the real provider. |
| AH-MEAL-AC2 | A plan cannot be activated if a rule changed after it was validated, until it is re-validated. |
| AH-MEAL-AC3 | Plan generation costs stay within the per-household guardrail (metered). |


## 10. Pantry and stock ledger (AH-PAN)

**Drop 1.** Know roughly what is in the pantry, fridge and freezer, so lists only show what is needed and "do we have X?" has an answer.


### 10.1 User stories

- As a partner at the shop, I want to ask "do we have potatoes?" and get an answer with when it was last checked.
- As the planner, I want cooked meals to come off stock automatically.
- As a household, we want one monthly stock check, not weekly chores.


### 10.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-PAN-01 | Pantry items: product, place (pantry, fridge, freezer, other), unit, current quantity, low-stock level, estimate marker, last checked date. | AH-024 |
| AH-PAN-02 | Every quantity change is a stock_movement row (initial, purchase, meal_use, check_adjust, waste, manual, reversal) with its source (list item, photo item, slip line, meal slot, check line or message). The ledger is append-only; the current quantity is derived from it. [SAFE] | AH-024 |
| AH-PAN-03 | Cooked meals deduct their ingredients (scaled by portions) from matching pantry items; unmatched ingredients are skipped and listed for a check, never guessed. | AH-025 |
| AH-PAN-04 | Manual add and adjust from the Pantry screen and by voice ("we bought 2 kg of rice", "we finished the milk"). | AH-031 |
| AH-PAN-05 | "Do we have X?" answers from stock, with quantity, place and last-checked date, from chat or voice anywhere in the app; it offers to add the item to the list if low. | AH-031, AH-013 |
| AH-PAN-06 | Monthly stock check: a reminder on the household's chosen day; photo first (AH-PHOTO), with voice and a tick-list (plus and minus) as alternatives. Completing it writes check_adjust movements. | AH-030 |
| AH-PAN-07 | A quantity that came from a photo or estimate is marked as an estimate until a member counts it. | AH-024, AH-028 |
| AH-PAN-08 | Items below their low-stock level appear on Today and in the running-low check. | AH-024, AH-033, AH-038 |


### 10.3 Business rules

| ID | Rule |
| --- | --- |
| AH-PAN-R1 | The stock check is monthly (D-002). |
| AH-PAN-R2 | Quantities are never overwritten; only new movements change them. |
| AH-PAN-R3 | An item not seen or not counted is never set to zero automatically. |
| AH-PAN-R4 | Pantry stock can go up in Drop 1 through photos, mark bought and manual or voice adjustments (D-015). |


### 10.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Pantry lookup | "Do we have potatoes?" "Het ons aartappels?" | Data-only answer | pantry view |
| Mark used up | "We finished the milk." | Confirm card; optional add to list | pantry edit |
| Monthly stock check | "Start the stock check." | Opens the check, photo first | pantry edit |


### 10.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Pantry | page-05-pantry.png | Monthly, photo-first check; "Take photos" entry; estimate markers |
| Stock check (voice and tick-list) | Not in the concepts | Tick-list with plus and minus; voice prompt at top |


### 10.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Monthly stock check due | Pantry editors | "Time for the monthly stock check. It takes about 10 minutes with photos." |


### 10.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Pantry | No items | "Your pantry is empty. Take photos of your shelves and I'll make the list. You only need to check it." |
| Pantry | Never checked | Banner "Not checked yet. Numbers are estimates." |
| Stock check | Nothing tracked | "Nothing to check yet." |


### 10.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-PAN-AC1 | The current quantity always equals the sum of the item's movements (property test). |
| AH-PAN-AC2 | "Do we have X?" is correct in 90% of spot checks in the beta. |
| AH-PAN-AC3 | An UPDATE or DELETE on stock_movement fails at database level. |


## 11. Photo stock-taking (AH-PHOTO)

**Drop 1.** Build and check the pantry list from shelf photos (D-011), with the member confirming every item before anything is saved, and photos deleted after processing (D-016).


### 11.1 User stories

- As Monique, I want to photograph my shelves and get a list I only have to correct.
- As a household doing the monthly check, I want to see only what changed or ran low.
- As a privacy-minded adult, I want the photos gone once they have been read.


### 11.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-PHOTO-01 | A photo session has a purpose (pantry_setup, monthly_check, restock) and places. Guided capture: one shelf per photo, area label, retake prompts for blur or low light, several photos per area. | AH-026, AH-029 |
| AH-PHOTO-02 | Photos upload to a private bucket with server-side encryption via presigned URLs that expire in 10 minutes. At most 25 photos per session and a monthly cap per household (150 in beta). [TP] [J?] | AH-026, AH-018 |
| AH-PHOTO-03 | The vision model returns structured JSON only (schema-validated, one repair retry): name, size, category, estimated quantity, unit, quantity basis (counted, fill_estimate, unknown), confidence and flags. [TP] | AH-027 |
| AH-PHOTO-04 | Items from several photos of the same area are merged; overlapping counts take the larger value and are flagged for a check. | AH-027 |
| AH-PHOTO-05 | Matching: learned household alias, then catalogue similarity, then ask. An unmatched name creates a proposed product with allergen status unknown. [SAFE] | AH-027 |
| AH-PHOTO-06 | Allergen tags are applied after matching, in code; members with a matching allergy get a warning chip; unknown allergen items are shown as "allergen info needed" and are held from lists and plans. [SAFE] | AH-027, AH-028 |
| AH-PHOTO-07 | Monthly check diff: same (within 15 percent or one pack, collapsed), increase, decrease, new, and not seen (asked last, never zeroed). | AH-030 |
| AH-PHOTO-08 | Review list groups: needs attention, changed or new, running low, not seen, same as before (N). Each row can be confirmed, edited, rejected; members can add items by hand. | AH-028, AH-029 |
| AH-PHOTO-09 | "Confirm all confident items" confirms only items at or above 0.70 confidence with no flags. | AH-028 |
| AH-PHOTO-10 | Save needs an explicit confirmed flag and the item ids; it runs in one idempotent transaction that writes pantry items and initial or check_adjust movements. The AI cannot call it. [SAFE] | AH-028 |
| AH-PHOTO-11 | Photos are deleted right after extraction by default; an owner may choose to keep them until the review is saved or cancelled, at most 24 hours. A lifecycle rule and a daily job are the backstop. Never kept for training or analytics. [SAFE] | AH-026, AH-040 |
| AH-PHOTO-12 | A session left in capturing or review for 7 days expires and any remaining photos are deleted. | AH-026 |
| AH-PHOTO-13 | The pantry set-up step in onboarding uses the same flow and can be skipped. | AH-029 |
| AH-PHOTO-14 | "Look again" retries a single photo with a larger model, counted against the cap. | AH-027, AH-018 |


### 11.3 Business rules

| ID | Rule |
| --- | --- |
| AH-PHOTO-R1 | Never auto-save: nothing from a photo reaches the pantry until a member taps Save (D-011). |
| AH-PHOTO-R2 | Images consent (purpose images) is recorded before the first photo. |
| AH-PHOTO-R3 | Photos are temporary (D-016, approved 26 Nov 2026). |
| AH-PHOTO-R4 | The model never invents a brand or size it cannot read; unknown is preferred to a guess. |
| AH-PHOTO-R5 | Logs never contain image bytes or item text, only ids, tokens and cost. |


### 11.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Photo set-up or check | "Let's set up my pantry from photos." "Take photos of the fridge." | Opens the guided camera; review list after reading | pantry edit |


### 11.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Photo capture | Not in the concepts | Pantry, Fridge, Freezer tabs; one shelf at a time; progress per area |
| Photo review list | Not in the concepts | Confidence chips, estimate markers, allergen warnings, needs-a-check group, Save |
| Monthly check review | Not in the concepts | Same list; "Same as before (N)" collapsed; not-seen last |


### 11.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Photos read, review ready | The member who took them | "Your shelf photos are ready to check." |
| Session about to expire | The member | "Your stock check from {date} expires tomorrow." |


### 11.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Photo capture | No photos yet | "Start with one shelf. Add more photos if things are hidden." |
| Photo review | Nothing detected | "I couldn't see any products. Try a closer photo, or add items by voice." |
| Photo review | Monthly check, nothing changed | "Everything looks the same as last month." |
| Photo review | All photos failed | "Something went wrong reading the photos. Nothing was saved." |
| Photo stock-taking | Switched off by owner | Entry hidden; voice and tick-list remain |


### 11.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-PHOTO-AC1 | Photo tests (07-testing/photo-stock-tests.md) pass, including "nothing saved before Save" and "photos deleted after extraction". |
| AH-PHOTO-AC2 | A first pantry set-up of about 20 photos is accepted with 10 or fewer corrections in most beta households. |
| AH-PHOTO-AC3 | No stock_photo_item reaches the pantry unless its status is confirmed, edited or added (database check). |


## 12. Shopping lists (AH-SHOP)

**Drop 1.** Turn the plan, minus what is in stock, into the lists the family actually shops with, all through the AllergenGuard, and restock the pantry with mark bought.


### 12.1 User stories

- As the planner, I want a meat list, a monthly bulk list and four weekly fresh lists built for me.
- As the shopper, I want a live list my partner can add to while I shop.
- As the shopper, when I get home I want to tick what I bought and have the pantry updated.


### 12.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-SHOP-01 | List builder: from the active plan minus stock, build a meat list, a monthly bulk list, four weekly fresh lists and an extras list, grouped by aisle category, with quantities rounded to pack sizes. | AH-032 |
| AH-SHOP-02 | Every item, from the builder, the UI or the AI, passes the AllergenGuard; blocked items are logged and held items go to the tray. [SAFE] | AH-032 |
| AH-SHOP-03 | Weekly lists start with a "check these are finished or running low" section: items the plan expects to have run out and items below low-stock level. Answers adjust stock and add items. | AH-033 |
| AH-SHOP-04 | Live shared list: changes show on other devices within about 2 seconds; shop mode with large tick boxes, grouped by aisle, screen kept awake. [TP] | AH-034 |
| AH-SHOP-05 | Mark bought: ticked items show on an "I'm home: add what I bought" card with editable quantity and an optional price; confirm writes purchase movements (source: the list item), and a manual price point when a price is given. | AH-035 |
| AH-SHOP-06 | Marking bought is idempotent per item; an item can be un-marked within 24 hours, which writes a reversal movement. | AH-035 |
| AH-SHOP-07 | Weekly shop reminder on the household's shopping day; copy the list as text for Sixty60 and share to WhatsApp through the device share sheet. | AH-036 |
| AH-SHOP-08 | Price estimates per item from the latest price point are shown with shopping view; "grocery money left" needs budget view (Drop 2). | AH-035, AH-048 |
| AH-SHOP-09 | Shopping screens: list overview, weekly list with the running-low section, shop mode, I'm home card, blocked-item banner and allergen tray for owners. | AH-037 |


### 12.3 Business rules

| ID | Rule |
| --- | --- |
| AH-SHOP-R1 | Every list item passes the AllergenGuard; there is no other insert path (and the trigger backs it up). |
| AH-SHOP-R2 | An item only one member excludes may stay on the list (others eat it); allergies block for everyone. |
| AH-SHOP-R3 | Mark bought restocks the pantry in Drop 1 without slips (D-015, approved 26 Nov 2026). |
| AH-SHOP-R4 | In Drop 2, a slip line that matches an item already marked bought (same product, within 3 days, quantity within 20 percent) adds only the price, never stock again. |
| AH-SHOP-R5 | Non-food items skip allergen checks and get no pantry movement unless the household tracks them. |


### 12.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Build lists | "Build the lists for December." | Lists built through the guard | shopping edit |
| Add to list | "Add dishwasher tablets." "Put peanut butter on the list." | Adds through the guard; explains blocks | shopping edit |
| This week's shop | "What do I need to buy this week?" "Send the week 2 list to my WhatsApp." | Shows list and running-low section; share sheet | shopping view |
| Running low answers | "We still have rice, the oil is low, the coffee is finished." | Adjusts stock and adds items, with confirm | shopping edit |
| Mark bought | "I'm home, add what I bought." "We bought two kilos of rice and the milk." | Card with quantities and optional price; confirm restocks | shopping edit |


### 12.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Shopping | page-06-shopping.png | Add the running-low section at the top of weekly lists, the I'm home card and the blocked-item banner for owners |


### 12.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Weekly shop reminder | Shopping editors | "This week's list has {n} items and {m} to check." |
| Someone added to the list while you shop | Members in shop mode | In-app live update only |


### 12.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Shopping | No lists | "No lists yet. Make a meal plan, or just say: add milk." |
| Weekly list | No running-low items | Section hidden |
| I'm home | Nothing ticked | "Tick what you bought first." |


### 12.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-SHOP-AC1 | No unsafe food item can be inserted from the UI, AI or builder (allergen tests A-10 to A-20). |
| AH-SHOP-AC2 | Mark bought adds stock once; repeating the request does not add it twice. |
| AH-SHOP-AC3 | A second device sees a ticked item within about 2 seconds on a normal connection. |


## 13. Today and notifications (AH-TODAY)

**Drop 1.** One glance at what matters today, and a few useful reminders, without nagging.


### 13.1 User stories

- As an adult, I want to open the app and see today's meals, this week's shop and anything waiting for me.


### 13.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-TODAY-01 | Today cards, each needing its feature's view: today's meals, this week's shop and running-low items, low stock, stock check due, pending confirms, allergen tray (owners). | AH-038 |
| AH-TODAY-02 | In Drop 2, a grocery money card shows only to members with budget view. [D2] | AH-050 |
| AH-TODAY-03 | Push notifications via one provider; quiet hours 21:00 to 07:00 household time (fixed in Phase 1); members switch push off per device in Settings. [TP] | AH-036 |
| AH-TODAY-04 | A notifications inbox lists the last 30 days. | AH-036 |
| AH-TODAY-05 | Push text never contains health data or money amounts; detail is shown in the app. [SAFE] | AH-036 |


### 13.3 Business rules

| ID | Rule |
| --- | --- |
| AH-TODAY-R1 | No fetch times, chores or warranty cards in Phase 1. |
| AH-TODAY-R2 | At most one budget push per member per day (Drop 2). |


### 13.4 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Today | page-03-today.png | Remove fetch times, chores and warranty cards; add running low this week and stock check due; grocery card only in Drop 2 with budget view |
| Notifications inbox | Not in the concepts | - |


### 13.5 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Today | New household | "Welcome to Arvi Home. Start by telling me who lives here, or ask me to plan next week's meals." |
| Today | No plan, no lists | One card: "No meals planned yet." |
| Notifications | None | "You're all caught up." |


### 13.6 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-TODAY-AC1 | Every Today card is hidden for a member without view on its feature. |
| AH-TODAY-AC2 | No push text contains an amount or a health term (test on the templates). |


## 14. Privacy and POPIA (AH-PRIV)

**Drop 1.** Collect only what is needed, get the right consents, and let a household take its data out or delete it (D-012).


### 14.1 User stories

- As an adult, I want to know what Arvi keeps and why before I start.
- As the primary owner, I want to download our data or delete the household.


### 14.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-PRIV-01 | A privacy notice is shown and accepted (version recorded) before a household is created. [J?] | AH-040, AH-011 |
| AH-PRIV-02 | Consents recorded per purpose (privacy_notice, health_data, child_data, voice_processing, images) with notice version, who gave it and for whom; withdrawing is a new timestamp, never a delete. | AH-040 |
| AH-PRIV-03 | Withdrawing health_data consent archives that member's rules after a warning that plans can no longer protect them; withdrawing images consent switches photo stock-taking off for that adult. [SAFE] | AH-040 |
| AH-PRIV-04 | Export: an owner requests a household export (JSON plus CSV in a zip) that is ready within 24 hours and downloadable for 7 days. | AH-040 |
| AH-PRIV-05 | Delete household: the primary owner deletes the household after re-typing its name; personal data is erased within 30 days, files at once, and backups roll off within 35 days. [J?] | AH-040 |
| AH-PRIV-06 | An adult can delete their own account; their member row is anonymised and household data stays with the household. | AH-040 |
| AH-PRIV-07 | Hosting in AWS af-south-1 (Cape Town); sign-in data with Logto Cloud pending the region and transfer check (T-17). [TP] | AH-041 |
| AH-PRIV-08 | Audit log of sensitive actions (permission and flag changes, rule changes, allergen confirms, consent, export, delete); owners can read it. | AH-002, AH-040 |


### 14.3 Business rules

| ID | Rule |
| --- | --- |
| AH-PRIV-R1 | Health data (allergies, diet profiles) is special personal information and needs consent first. |
| AH-PRIV-R2 | Kids' data is processed with an adult's consent and kept to a name, rules and portions. |
| AH-PRIV-R3 | No real household data in repos, fixtures or demos; synthetic data only. |
| AH-PRIV-R4 | No analytics in beta; crash reporting with personal data scrubbed. |


### 14.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Export or delete | "Download our data." "Delete our household." | Explains and links to Settings; the AI cannot do either | owner |


### 14.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Settings: privacy | Not in the concepts | Notice, consents, export, delete, keep-photos option |


### 14.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Export ready | The requesting owner | "Your Arvi Home export is ready for 7 days." |


### 14.7 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-PRIV-AC1 | Health-data rules cannot be stored without a consent row (API and database). |
| AH-PRIV-AC2 | Export contains every household table the member's household owns and nothing from another household. |
| AH-PRIV-AC3 | After delete, no personal data for that household is readable from the app or API. |


## 15. Slip scanning and prices (AH-SLIP)

**Drop 2.** Read till slips to record prices, add stock that was not marked bought, and (if on) feed grocery spend, without ever counting stock twice.


### 15.1 User stories

- As the shopper, I want to snap the slip and have prices and stock updated after one check.
- As the planner, I want to see how much chicken fillets cost over time.


### 15.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-SLIP-01 | Upload a slip as photos (long slips in several parts) or a PDF; files are private and encrypted; a duplicate (same file hash) shows the earlier slip. | AH-042 |
| AH-SLIP-02 | Extraction to staged lines with store, date, lines, discounts and total; sum check in Go within 1 cent per line; mismatches go to review. | AH-042 |
| AH-SLIP-03 | Product matching: learned store alias, then similarity, then ask; confidence below 0.8 or no match marks the line for review; the alias is learned on confirm. | AH-043 |
| AH-SLIP-04 | Confirming a slip, in one transaction: writes price points, adds purchase movements for lines not already marked bought, reconciles the rest, and (if budget is on) records grocery spend. [SAFE] | AH-044 |
| AH-SLIP-05 | Reconcile: a line matches an item marked bought if it is the same product, within 3 days and with quantity within 20 percent; the line then stores the list item and adds no stock. [SAFE] | AH-044 |
| AH-SLIP-06 | New products from slips start with allergen status unknown. [SAFE] | AH-043 |
| AH-SLIP-07 | Price history per product, with "what did we pay" answers as a data-only intent. | AH-043 |
| AH-SLIP-08 | Slip scan screens: camera, review card with unclear lines first, budget category column only with budget view. | AH-045 |
| AH-SLIP-09 | Slip images are kept for 90 days, then deleted; extracted lines and prices stay. [J?] | AH-042, AH-040 |


### 15.3 Business rules

| ID | Rule |
| --- | --- |
| AH-SLIP-R1 | Stock is never counted twice: a reconciled line has no purchase movement (database check). |
| AH-SLIP-R2 | All money is integer cents (ZAR). |
| AH-SLIP-R3 | Images never go to logs or analytics. |


### 15.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Scan a slip | "Scan my Checkers slip." | Upload, extract, review card, confirm | slips edit |
| Prices | "What did we pay for chicken fillets last month?" | Data-only | slips view |


### 15.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Slip scan | page-07-slip-scan.png | Budget category column only with budget view |


### 15.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Slip needs a check | The uploader | "Your slip has 3 lines to check." |


### 15.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Slips | None | "No slips yet. Snap your next till slip." |
| Prices | No history | "No prices yet. They appear when you add a price while marking items bought, and from slips." |


### 15.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-SLIP-AC1 | 95% of slip lines read correctly after the first month (synthetic fixtures in CI; beta spot checks). |
| AH-SLIP-AC2 | A slip confirmed after mark bought adds prices only, never extra stock (test). |
| AH-SLIP-AC3 | Confirming the same slip twice changes nothing the second time. |


## 16. Budget (basic) (AH-BUD)

**Drop 2.** A simple household budget set up by chat, visible only to those the owners choose, with grocery actuals from slips and gentle nudges. Optional: nothing else depends on it.


### 16.1 User stories

- As an owner, I want to say "set up a simple budget for us" and get a template I can adjust.
- As an owner, I want to move R500 from eating out to groceries by asking, and undo it if I change my mind.


### 16.2 Functional requirements

| ID | Requirement | Tasks |
| --- | --- | --- |
| AH-BUD-01 | Budget set-up by chat: a template of categories and monthly allocations, the month start day (payday), all as proposals with confirm. | AH-046 |
| AH-BUD-02 | Change allocations by asking ("move R500 from eating out to groceries", "cut streaming by R200 from January") with a before-and-after card, confirm and undo. | AH-047 |
| AH-BUD-03 | Grocery actuals come from confirmed slips (and optional mark bought prices, flagged as estimates). | AH-048 |
| AH-BUD-04 | Meal plan cost cap applies only if budget is on; the cap is never shown to members without budget view. | AH-048 |
| AH-BUD-05 | Nudges at 80 and 100 percent of groceries, when the weekly shop estimate exceeds what is left, and at month end, only to members with budget view. | AH-048 |
| AH-BUD-06 | Budget screen: month view, categories, planned against actual, history of changes. No upload button in Phase 1. | AH-049 |
| AH-BUD-07 | Budget is owners only by default (adults none) and switched on in Drop 2. | AH-050 |


### 16.3 Business rules

| ID | Rule |
| --- | --- |
| AH-BUD-R1 | Budget is optional: with budget off, meals, pantry, shopping and slips work fully, and nothing shows a budget figure. |
| AH-BUD-R2 | All maths in Go with integer cents. |
| AH-BUD-R3 | Suggestions are never applied without confirm. |
| AH-BUD-R4 | No more than one budget push per member per day; push text has no amounts. |


### 16.4 Chat and voice intents

| Intent | Example prompts | What happens | Needs |
| --- | --- | --- | --- |
| Budget status | "How much grocery money is left?" | Reads budget and actuals | budget view |
| Change budget | "Move R500 from eating out to groceries." "Undo that." | Before-and-after card, confirm, undo | budget manage |
| Set up budget | "Set up a simple budget for us." "Our payday is the 25th." | Template as proposals | budget manage |


### 16.5 Screens

| Screen | Concept | Phase 1 differences and notes |
| --- | --- | --- |
| Budget | page-08-budget.png | No upload button; owners only by default |


### 16.6 Notifications

| Trigger | Who gets it | Text |
| --- | --- | --- |
| Grocery budget update | Budget viewers | "Grocery budget update" (no amount in push) |


### 16.7 Empty states

| Where | Condition | What the member sees |
| --- | --- | --- |
| Budget | No budget | "No budget yet. Say: set up a simple budget for us." |
| Budget | No slips this month | Actual R0 with "No slips this month yet" |


### 16.8 Acceptance criteria

| ID | Criterion |
| --- | --- |
| AH-BUD-AC1 | With budget off, every Drop 1 and slips test still passes. |
| AH-BUD-AC2 | An undo restores the exact previous allocations. |
| AH-BUD-AC3 | A member without budget view never sees a figure (permission suite rerun in Drop 2). |


## 17. Non-functional requirements

| ID | Area | Requirement | Tasks |
| --- | --- | --- | --- |
| AH-NFR-01 | Privacy | POPIA first: minimal data, consents per purpose, export and delete, af-south-1 hosting, audit log of sensitive actions. | AH-040, AH-002 |
| AH-NFR-02 | Privacy | Household isolation: every household-owned row carries household_id; links between household rows use composite keys so they cannot cross households; isolation tests in CI. | AH-002 |
| AH-NFR-03 | Security | TLS everywhere; files encrypted at rest; presigned URLs expire in 10 minutes; secrets in a secret store, never in the repo. | AH-001, AH-026 |
| AH-NFR-04 | Performance | API p95 under 300 ms for reads and 600 ms for writes at beta load; data-only answers under 1 second; chat first token under 3 seconds. | AH-013 |
| AH-NFR-05 | Performance | Monthly plan generation under 90 seconds in the background with progress shown; photo reading under 20 seconds per photo. | AH-020, AH-027 |
| AH-NFR-06 | Offline | Online-first (D-007): a clear "No connection" banner; reads show the last loaded data; writes are not queued in Phase 1. Offline shop mode is later. | AH-010, AH-034 |
| AH-NFR-07 | AI cost | Target R30 or less per household per month: data-only path, small model first, prompt caching, 3 repair rounds, photo caps, metering in ai_usage_daily, soft and hard daily caps, daily cost report. | AH-018 |
| AH-NFR-08 | Accessibility | WCAG 2.1 AA contrast in the dark theme, text scaling to 200%, screen-reader labels on all controls, tap targets at least 44 px, voice as an alternative to typing. | AH-010 |
| AH-NFR-09 | Voice | en-ZA recognition with en-GB fallback; Afrikaans food words; no audio stored. | AH-017 |
| AH-NFR-10 | Platforms | iOS, Android and web from one Flutter codebase; Riverpod, no setState; business logic separate from screens; sidebar or drawer, no bottom navigation. | AH-001, AH-010 |
| AH-NFR-11 | Reliability | Daily backups with point-in-time recovery for 7 days; a failed AI call never loses member input; jobs retry with backoff. | AH-001, AH-041 |
| AH-NFR-12 | Quality | Tests first for allergens, permissions, the stock ledger and saving photo results; CI must be green to merge; one small PR per task. | All |
| AH-NFR-13 | Observability | Structured logs without personal data or image bytes; crash reporting with scrubbing; no product analytics in beta. | AH-041 |
| AH-NFR-14 | Language | South African English in all copy; ZAR currency (R), dates as 26 Nov 2026, 24-hour time. | AH-010 |


## 18. Out of scope

Not in Phase 1. If a family asks, the AI says it is not available yet and saves a note; it never fakes a feature.

| Item | Moves to | Why |
| --- | --- | --- |
| Kids' app, kid logins, kid invites | Phase 2 | D-004, D-009 |
| Chores and rewards | Phase 2 | Lives in the kids' app |
| Calendar, events, fetch reminders, calendar sync | Phase 2 | Goes with the kids' app |
| Helper role (domestic worker, nanny) | Phase 2 | Not needed for the beta |
| Budget upload (PDF, Excel, photo) | Phase 3 | Template by chat is enough for the beta |
| Expenses beyond groceries, savings goals, documents vault | Phase 3 | Money and paperwork phase |
| Calorie targets and coaching | Phase 3 | Nutrition data and health liability |
| Offline shop mode | Later | Online-first (D-007) |
| Retailer ordering integrations | Later | No public Sixty60 API; copy and share instead |
| Keeping shelf photos for later use or training | Not planned | D-016 |
| "Rather not" soft rules | Not planned | D-001 |
| Social login and extra profile fields | Not planned | D-012 |
| Multi-currency | Not planned | ZAR only for now |


## 19. Assumptions

- Beta is about 6 households (the founding household plus five friends and family) with synthetic test data in all environments except their own live data.
- Every beta adult has a smartphone with a camera and can receive email or SMS codes.
- Logto Cloud is acceptable for the beta given the minimal sign-in data (D-013); the region and transfer basis are confirmed before public launch (T-17).
- One AI provider can supply chat, structured output, vision and embeddings at the cost assumed (about R0.04 per photo); recalculated once T-02 and T-04 are decided.
- The ingredient catalogue starts from a hand-curated list of about 300 South African ingredients with allergen tags, reviewed by Jeandre and Monique (T-11).
- Shoppers mostly use Checkers, Pick n Pay, Woolworths and Spar; slip formats are tested with synthetic fixtures only.
- Build effort is about 88 days (Drop 1 about 66, Drop 2 about 22) on the Tradesman platform patterns.
- The concept PNGs are the visual reference; where they differ from this document, this document wins.


## 20. Open items

| ID | Item | Who decides | Needed by |
| --- | --- | --- | --- |
| O-01 | Logto Cloud region and POPIA cross-border transfer basis (T-17) | Tech Planner and POPIA adviser | Before public launch |
| O-02 | AI provider, models and vision provider, including no training on images (T-02, T-04) | Tech Planner | Before AH-013 goes live |
| O-03 | Retention periods proposed here: audit log 24 months, slip images 90 days, erase within 30 days, backups 35 days | Jeandre | Before beta |
| O-04 | Privacy notice wording and consent texts | Jeandre (with an adviser) | Before beta |
| O-05 | Ingredient and allergen seed source and review (T-11) | Jeandre and Monique | Before AH-007 |
| O-06 | Database trigger as the allergen backstop (T-13) and row-level security depth (T-07) | Tech Planner | Before AH-002 and AH-009 |
| O-07 | Proposed schema (03-data-model/schema.sql) needs Jeandre's OK before any migration is pushed | Jeandre | Before AH-002 |
| O-08 | Monthly photo cap per household (150 proposed) and plan-based caps later (T-19) | Jeandre | Before beta |
| O-09 | Mark-bought un-mark window (24 hours proposed) and reconcile tolerances (3 days, 20 percent) | Jeandre | Before AH-035 |
| O-10 | D-005 (re-phasing), D-006 (fail closed on unknown allergens) and D-007 (platforms) are still marked proposed in the decisions log; this scope assumes them | Jeandre | Before beta |


## 21. Traceability: requirements to tasks

Every requirement and the tasks that deliver it. 136 requirements (122 functional, 14 non-functional), 52 business rules and 38 acceptance criteria. Every one of the 51 tasks delivers at least one functional requirement; AH-NFR-12 (quality) applies to all tasks. The reverse view (task to requirements) is in each task file in `06-tasks/`.

| Requirement | Module | Drop | Tasks |
| --- | --- | --- | --- |
| AH-AUTH-01 | Sign-in and accounts | Drop 1 | AH-003, AH-010 |
| AH-AUTH-02 | Sign-in and accounts | Drop 1 | AH-003 |
| AH-AUTH-03 | Sign-in and accounts | Drop 1 | AH-003 |
| AH-AUTH-04 | Sign-in and accounts | Drop 1 | AH-003, AH-011 |
| AH-AUTH-05 | Sign-in and accounts | Drop 1 | AH-003, AH-010 |
| AH-AUTH-06 | Sign-in and accounts | Drop 1 | AH-003 |
| AH-AUTH-07 | Sign-in and accounts | Drop 1 | AH-003, AH-004 |
| AH-HH-01 | Household, members and onboarding | Drop 1 | AH-004 |
| AH-HH-02 | Household, members and onboarding | Drop 1 | AH-004, AH-011 |
| AH-HH-03 | Household, members and onboarding | Drop 1 | AH-004 |
| AH-HH-04 | Household, members and onboarding | Drop 1 | AH-004, AH-005 |
| AH-HH-05 | Household, members and onboarding | Drop 1 | AH-004, AH-012 |
| AH-HH-06 | Household, members and onboarding | Drop 1 | AH-004 |
| AH-HH-07 | Household, members and onboarding | Drop 1 | AH-011, AH-029, AH-039 |
| AH-HH-08 | Household, members and onboarding | Drop 1 | AH-011 |
| AH-HH-09 | Household, members and onboarding | Drop 1 | AH-004 |
| AH-PERM-01 | Roles, permissions and feature flags | Drop 1 | AH-005, AH-050 |
| AH-PERM-02 | Roles, permissions and feature flags | Drop 1 | AH-005, AH-012 |
| AH-PERM-03 | Roles, permissions and feature flags | Drop 1 | AH-005 |
| AH-PERM-04 | Roles, permissions and feature flags | Drop 1 | AH-005 |
| AH-PERM-05 | Roles, permissions and feature flags | Drop 1 | AH-005, AH-012 |
| AH-PERM-06 | Roles, permissions and feature flags | Drop 1 | AH-006 |
| AH-PERM-07 | Roles, permissions and feature flags | Drop 1 | AH-013, AH-006 |
| AH-PERM-08 | Roles, permissions and feature flags | Drop 1 | AH-013, AH-016 |
| AH-PERM-09 | Roles, permissions and feature flags | Drop 1 | AH-036 |
| AH-PERM-10 | Roles, permissions and feature flags | Drop 1 | AH-008 |
| AH-PERM-11 | Roles, permissions and feature flags | Drop 1 | AH-012, AH-029 |
| AH-DIET-01 | Diet rules and allergens | Drop 1 | AH-008 |
| AH-DIET-02 | Diet rules and allergens | Drop 1 | AH-008, AH-040 |
| AH-DIET-03 | Diet rules and allergens | Drop 1 | AH-007 |
| AH-DIET-04 | Diet rules and allergens | Drop 1 | AH-009 |
| AH-DIET-05 | Diet rules and allergens | Drop 1 | AH-009, AH-032 |
| AH-DIET-06 | Diet rules and allergens | Drop 1 | AH-002, AH-009 |
| AH-DIET-07 | Diet rules and allergens | Drop 1 | AH-009, AH-032 |
| AH-DIET-08 | Diet rules and allergens | Drop 1 | AH-007, AH-032 |
| AH-DIET-09 | Diet rules and allergens | Drop 1 | AH-009, AH-020, AH-032 |
| AH-DIET-10 | Diet rules and allergens | Drop 1 | AH-008, AH-011 |
| AH-DIET-11 | Diet rules and allergens | Drop 1 | AH-032, AH-011 |
| AH-DIET-12 | Diet rules and allergens | Drop 1 | AH-022 |
| AH-CHAT-01 | Chat, voice, memory and AI actions | Drop 1 | AH-015 |
| AH-CHAT-02 | Chat, voice, memory and AI actions | Drop 1 | AH-013 |
| AH-CHAT-03 | Chat, voice, memory and AI actions | Drop 1 | AH-014 |
| AH-CHAT-04 | Chat, voice, memory and AI actions | Drop 1 | AH-013, AH-018 |
| AH-CHAT-05 | Chat, voice, memory and AI actions | Drop 1 | AH-017 |
| AH-CHAT-06 | Chat, voice, memory and AI actions | Drop 1 | AH-017 |
| AH-CHAT-07 | Chat, voice, memory and AI actions | Drop 1 | AH-017 |
| AH-CHAT-08 | Chat, voice, memory and AI actions | Drop 1 | AH-016 |
| AH-CHAT-09 | Chat, voice, memory and AI actions | Drop 1 | AH-016, AH-012 |
| AH-CHAT-10 | Chat, voice, memory and AI actions | Drop 1 | AH-013, AH-014 |
| AH-CHAT-11 | Chat, voice, memory and AI actions | Drop 2 | AH-051 |
| AH-CHAT-12 | Chat, voice, memory and AI actions | Drop 1 | AH-013, AH-015 |
| AH-MEAL-01 | Meals | Drop 1 | AH-019, AH-023 |
| AH-MEAL-02 | Meals | Drop 1 | AH-019 |
| AH-MEAL-03 | Meals | Drop 1 | AH-020 |
| AH-MEAL-04 | Meals | Drop 1 | AH-020 |
| AH-MEAL-05 | Meals | Drop 1 | AH-020 |
| AH-MEAL-06 | Meals | Drop 1 | AH-020, AH-021 |
| AH-MEAL-07 | Meals | Drop 1 | AH-021 |
| AH-MEAL-08 | Meals | Drop 1 | AH-022 |
| AH-MEAL-09 | Meals | Drop 1 | AH-023 |
| AH-MEAL-10 | Meals | Drop 1 | AH-025 |
| AH-MEAL-11 | Meals | Drop 2 | AH-048 |
| AH-PAN-01 | Pantry and stock ledger | Drop 1 | AH-024 |
| AH-PAN-02 | Pantry and stock ledger | Drop 1 | AH-024 |
| AH-PAN-03 | Pantry and stock ledger | Drop 1 | AH-025 |
| AH-PAN-04 | Pantry and stock ledger | Drop 1 | AH-031 |
| AH-PAN-05 | Pantry and stock ledger | Drop 1 | AH-031, AH-013 |
| AH-PAN-06 | Pantry and stock ledger | Drop 1 | AH-030 |
| AH-PAN-07 | Pantry and stock ledger | Drop 1 | AH-024, AH-028 |
| AH-PAN-08 | Pantry and stock ledger | Drop 1 | AH-024, AH-033, AH-038 |
| AH-PHOTO-01 | Photo stock-taking | Drop 1 | AH-026, AH-029 |
| AH-PHOTO-02 | Photo stock-taking | Drop 1 | AH-026, AH-018 |
| AH-PHOTO-03 | Photo stock-taking | Drop 1 | AH-027 |
| AH-PHOTO-04 | Photo stock-taking | Drop 1 | AH-027 |
| AH-PHOTO-05 | Photo stock-taking | Drop 1 | AH-027 |
| AH-PHOTO-06 | Photo stock-taking | Drop 1 | AH-027, AH-028 |
| AH-PHOTO-07 | Photo stock-taking | Drop 1 | AH-030 |
| AH-PHOTO-08 | Photo stock-taking | Drop 1 | AH-028, AH-029 |
| AH-PHOTO-09 | Photo stock-taking | Drop 1 | AH-028 |
| AH-PHOTO-10 | Photo stock-taking | Drop 1 | AH-028 |
| AH-PHOTO-11 | Photo stock-taking | Drop 1 | AH-026, AH-040 |
| AH-PHOTO-12 | Photo stock-taking | Drop 1 | AH-026 |
| AH-PHOTO-13 | Photo stock-taking | Drop 1 | AH-029 |
| AH-PHOTO-14 | Photo stock-taking | Drop 1 | AH-027, AH-018 |
| AH-SHOP-01 | Shopping lists | Drop 1 | AH-032 |
| AH-SHOP-02 | Shopping lists | Drop 1 | AH-032 |
| AH-SHOP-03 | Shopping lists | Drop 1 | AH-033 |
| AH-SHOP-04 | Shopping lists | Drop 1 | AH-034 |
| AH-SHOP-05 | Shopping lists | Drop 1 | AH-035 |
| AH-SHOP-06 | Shopping lists | Drop 1 | AH-035 |
| AH-SHOP-07 | Shopping lists | Drop 1 | AH-036 |
| AH-SHOP-08 | Shopping lists | Drop 1 | AH-035, AH-048 |
| AH-SHOP-09 | Shopping lists | Drop 1 | AH-037 |
| AH-TODAY-01 | Today and notifications | Drop 1 | AH-038 |
| AH-TODAY-02 | Today and notifications | Drop 2 | AH-050 |
| AH-TODAY-03 | Today and notifications | Drop 1 | AH-036 |
| AH-TODAY-04 | Today and notifications | Drop 1 | AH-036 |
| AH-TODAY-05 | Today and notifications | Drop 1 | AH-036 |
| AH-PRIV-01 | Privacy and POPIA | Drop 1 | AH-040, AH-011 |
| AH-PRIV-02 | Privacy and POPIA | Drop 1 | AH-040 |
| AH-PRIV-03 | Privacy and POPIA | Drop 1 | AH-040 |
| AH-PRIV-04 | Privacy and POPIA | Drop 1 | AH-040 |
| AH-PRIV-05 | Privacy and POPIA | Drop 1 | AH-040 |
| AH-PRIV-06 | Privacy and POPIA | Drop 1 | AH-040 |
| AH-PRIV-07 | Privacy and POPIA | Drop 1 | AH-041 |
| AH-PRIV-08 | Privacy and POPIA | Drop 1 | AH-002, AH-040 |
| AH-SLIP-01 | Slip scanning and prices | Drop 2 | AH-042 |
| AH-SLIP-02 | Slip scanning and prices | Drop 2 | AH-042 |
| AH-SLIP-03 | Slip scanning and prices | Drop 2 | AH-043 |
| AH-SLIP-04 | Slip scanning and prices | Drop 2 | AH-044 |
| AH-SLIP-05 | Slip scanning and prices | Drop 2 | AH-044 |
| AH-SLIP-06 | Slip scanning and prices | Drop 2 | AH-043 |
| AH-SLIP-07 | Slip scanning and prices | Drop 2 | AH-043 |
| AH-SLIP-08 | Slip scanning and prices | Drop 2 | AH-045 |
| AH-SLIP-09 | Slip scanning and prices | Drop 2 | AH-042, AH-040 |
| AH-BUD-01 | Budget (basic) | Drop 2 | AH-046 |
| AH-BUD-02 | Budget (basic) | Drop 2 | AH-047 |
| AH-BUD-03 | Budget (basic) | Drop 2 | AH-048 |
| AH-BUD-04 | Budget (basic) | Drop 2 | AH-048 |
| AH-BUD-05 | Budget (basic) | Drop 2 | AH-048 |
| AH-BUD-06 | Budget (basic) | Drop 2 | AH-049 |
| AH-BUD-07 | Budget (basic) | Drop 2 | AH-050 |
| AH-NFR-01 | NFR: Privacy | Drop 1 | AH-040, AH-002 |
| AH-NFR-02 | NFR: Privacy | Drop 1 | AH-002 |
| AH-NFR-03 | NFR: Security | Drop 1 | AH-001, AH-026 |
| AH-NFR-04 | NFR: Performance | Drop 1 | AH-013 |
| AH-NFR-05 | NFR: Performance | Drop 1 | AH-020, AH-027 |
| AH-NFR-06 | NFR: Offline | Drop 1 | AH-010, AH-034 |
| AH-NFR-07 | NFR: AI cost | Drop 1 | AH-018 |
| AH-NFR-08 | NFR: Accessibility | Drop 1 | AH-010 |
| AH-NFR-09 | NFR: Voice | Drop 1 | AH-017 |
| AH-NFR-10 | NFR: Platforms | Drop 1 | AH-001, AH-010 |
| AH-NFR-11 | NFR: Reliability | Drop 1 | AH-001, AH-041 |
| AH-NFR-12 | NFR: Quality | Drop 1 | All |
| AH-NFR-13 | NFR: Observability | Drop 1 | AH-041 |
| AH-NFR-14 | NFR: Language | Drop 1 | AH-010 |


## 22. Appendix: concept screens

The concept PNGs are the visual reference (dark theme, sidebar, inline cards). Each shows a phone and a web view; build both from one responsive Flutter screen. Phase 1 differences are listed under each module's Screens. Concepts for Phase 2 and 3 (expenses, goals, documents, calendar, chores) and the outdated phases overview are in `design/` but are not built.

![Principles and open drawer: copy the drawer pattern; no bottom navigation.](../design/page-02-principles-and-drawer.png)

*Principles and open drawer: copy the drawer pattern; no bottom navigation.*

![Today: remove fetch times, chores and warranty cards; add running low and stock check due; grocery card in Drop 2 only.](../design/page-03-today.png)

*Today: remove fetch times, chores and warranty cards; add running low and stock check due; grocery card in Drop 2 only.*

![Meals: no calorie figures; swaps and portions shown.](../design/page-04-meals.png)

*Meals: no calorie figures; swaps and portions shown.*

![Pantry: monthly, photo-first stock check; estimate markers; photo screens are new.](../design/page-05-pantry.png)

*Pantry: monthly, photo-first stock check; estimate markers; photo screens are new.*

![Shopping: add the running-low section, the I'm home card and the blocked-item banner.](../design/page-06-shopping.png)

*Shopping: add the running-low section, the I'm home card and the blocked-item banner.*

![Family: strict rule chips only; kids by name and rules; no helper.](../design/page-14-family.png)

*Family: strict rule chips only; kids by name and rules; no helper.*

![Slip scan (Drop 2): budget category column only with budget view.](../design/page-07-slip-scan.png)

*Slip scan (Drop 2): budget category column only with budget view.*

![Budget (Drop 2): no upload button; owners only by default.](../design/page-08-budget.png)

*Budget (Drop 2): no upload button; owners only by default.*
