# UX principles

1. **Chat is home.** The app opens on chat with today's context. Every task can be done by asking.
2. **Voice is priority.** The mic button is the largest control on every screen (bottom right of the composer, as in the concepts). Push-to-talk by default; hands-free as a setting. The transcript is shown before sending; auto-send is a setting.
3. **No bottom navigation bar.** Navigation is a drawer on mobile (menu button top left) and a permanent sidebar on tablet and web. Do not use `BottomNavigationBar`, `NavigationBar` or any tab bar pinned to the bottom. In-screen segmented controls (e.g. Week 1 to 4 on Shopping) are fine.
4. **Cards bridge chat and screens.** Answers show inline cards (a list, a plan, a stock line, a budget line, a confirm card). Tapping a card opens the matching screen.
5. **Confirm, then change.** Anything the AI changes shows a before-and-after card with Confirm and Cancel. Undo where the data model allows.
6. **Hidden means hidden.** If a member may not see a feature, it is not in their sidebar, cards, notifications or AI answers. Never greyed out, never "upgrade to see".
7. **Safety is visible.** Rule chips show "Rule" (never "Prefers"). When the AllergenGuard blocks something, say what and why in plain words ("Not added: may contain peanuts, and Mia has a peanut allergy").
8. **Every screen works empty.** Each screen has an empty state that says what to ask or tap next (`07-testing/empty-states.md`).
9. **Plain South African English.** "Slip", "groceries", rands as `R1,250`, dates as `14 Sep 2026`, times as `15:30`. No tech talk.
10. **Follow the concepts.** Layout, colours and spacing come from the PNGs in `../design/` and the tokens derived from them. The look was approved with the concepts; do not redesign it.
11. **Photos are proposals.** Shelf photos produce a review list; nothing is saved until the member taps Save. Say plainly what the camera cannot see (inside packets, closed tubs, behind other items).
12. **Accessible.** 48 px minimum touch targets, text scales, contrast checked, screen-reader labels on mic and camera.
