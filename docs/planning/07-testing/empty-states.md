# Empty states

Every screen must work for a brand-new household (the second test pass). No spinners that never end, no "null", no crashes, no fake data in production.

| Screen | Empty condition | What the member sees | Primary action |
| --- | --- | --- | --- |
| Today | New household | "Welcome to Arvi Home. Start by telling me who lives here, or ask me to plan next week's meals." | Chips: "Add my family", "Plan next week" |
| Today | No plan, no lists | Cards hidden; one card: "No meals planned yet." | "Plan meals" |
| Chat | First open | Short welcome and 3 suggestion chips | Mic |
| Family | Only the owner | "Just you so far. Invite your partner, or add the kids by name." | Invite, Add a child |
| Family > rules | Member with no rules | "No food rules for Liam. Say: Liam doesn't eat fish." | Add rule |
| Meals | No plan | "No plan yet. Say: plan December for us." | Plan |
| Meals | Plan with needs_choice slots | Slot shows "Choose a meal" with safe options | Choose |
| Recipe library | None | "Recipes appear here as Arvi plans your meals, or tell me your favourites." | Add recipe |
| Pantry | No items | "Your pantry is empty. Take photos of your shelves and I'll make the list. You only need to check it." | Take photos, Add by voice |
| Pantry | Never checked | Banner: "Not checked yet. Numbers are estimates." | Start check (photos) |
| Photo capture | No photos yet | "Start with one shelf. Add more photos if things are hidden." | Camera |
| Photo review | Nothing detected | "I couldn't see any products. Try a closer photo, or add items by voice." | Retake, Add item |
| Photo review | Monthly check, nothing changed | "Everything looks the same as last month." | Done |
| Photo review | All photos failed | "Something went wrong reading the photos. Nothing was saved." | Retry, Use the tick list |
| Photo stock-taking | Switched off by owner | Entry hidden; voice and tick-list check remain | - |
| Shopping | Nothing ticked when "I'm home" is tapped | "Tick what you bought first." | - |
| Stock check | Nothing tracked | "Nothing to check yet." | Back |
| Shopping | No lists | "No lists yet. Make a meal plan, or just say: add milk." | Build lists |
| Shopping | Weekly list with no running-low items | Section hidden (not "0 items") | - |
| Allergen tray | Empty | Hidden from the screen | - |
| Slips (Drop 2) | None | "No slips yet. Snap your next till slip." | Camera |
| Prices | No history | "No prices yet. They appear when you add a price while marking items bought (and from slips in Drop 2)." | - |
| Budget (Drop 2) | No budget | "No budget yet. Say: set up a simple budget for us." | Set up |
| Budget (Drop 2) | Budget, no slips this month | Actual shows R0 with "No slips this month yet" | Scan |
| Notifications | None | "You're all caught up." | - |
| Safety log | None | "Nothing has been blocked." | - |
| Any screen | Feature switched off | Not in sidebar; deep link shows "This section is switched off" for owners, not found for others | Owners: "Switch on" |
| Any screen | No connection | Banner: "No connection. Changes will need signal." | Retry |
