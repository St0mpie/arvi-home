# Vision

## One line

Arvi Home runs the home for any family: you just ask, by voice or chat, and everyone in the house sees the same answer on their own phone.

## Why it exists

The founding household (Jeandre and Monique) has run monthly meal plans, grocery lists and the grocery budget through ChatGPT for weeks. The routine works. What fails:

1. **No interface.** You cannot check "do we have potatoes?" from the shop. The answers live in a long chat on one person's phone.
2. **Rules get missed.** ChatGPT sometimes ignores who does not eat what, and allergies are too important for "sometimes".
3. **No idea what was used.** Lists assume everything from last month was eaten, so the family re-checks the cupboards by hand every time.

Arvi Home fixes these with one shared household memory, rules enforced in code, a pantry that fills itself from photos of the shelves, and a quick-look screen for every member.

## Where it fits

Arvi Holdings' long-term goal is Arvi CEO/ERP/CRM for big clients. Small, quick-win apps come first; Arvi Tradesman is the first, and Arvi Home reuses its platform (Go, Postgres with pgvector, Flutter, chat, voice, confirm-before-execute) and shares one Logto sign-in with the other Arvi products. Arvi products collect minimal data and follow POPIA first, designed to go global later.

## Principles

1. **Chat first, voice is priority.** Open the app and ask. A sidebar (drawer on mobile) holds every section for people who prefer to tap. **No bottom navigation bar.**
2. **One shared memory.** Every fact is stored as household data, not chat text.
3. **Rules are never broken.** Dislikes and allergies are strict rules, validated in code before anyone sees a plan or a list.
4. **Arvi suggests, people decide.** Changes the AI proposes wait for a confirm.
5. **Numbers in code.** Money, stock and totals are calculated by the app, never by the model.
6. **Use only what you need.** Every module except core can be switched off without breaking the others.
7. **The main member decides who sees what.** Per-household feature flags and per-member permissions, enforced on the server and in the AI.

## Phases (re-phased 26 Nov 2026)

| Phase | Name | Contents |
| --- | --- | --- |
| 1, Drop 1 | Feed the family: meals, pantry, shopping | Adult sign-in (Logto), household, members (kids by name only), roles, permissions and feature flags, chat and voice, strict diet rules and allergens, monthly meal plan, pantry with photo stock-taking and a monthly check, shopping lists with the weekly running-low check and mark bought |
| 1, Drop 2 | Slips and budget | Slip scanning and prices, basic budget by chat, change by asking, grocery nudges |
| 2 | Kids and family schedule | Kids' app (kid login with parent consent), chores and rewards, family calendar with recurring events and fetch reminders, helper role |
| 3 | Money and paperwork | Budget upload, expenses, savings goals, warranties and policies vault, calorie targets and coaching |

Phase 2 starts while friends and family test Phase 1.
