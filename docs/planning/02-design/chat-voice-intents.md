# Chat and voice intents

Each intent maps to one or more AI tools (`05-ai/ai-tools.md`). "Data-only" intents are answered from the database without a model call when the parser is confident (cheaper and faster). The required permission is checked before the tool is offered to the model and again when it runs.

| Intent | Example prompts (spoken or typed) | What happens | Tool(s) | Needs |
| --- | --- | --- | --- | --- |
| Pantry lookup | "Do we have potatoes?" "How much rice is left?" "Het ons aartappels?" | Answers from stock with last-checked date; offers to add to the list if low | `pantry.lookup` (data-only) | pantry view |
| Mark used up | "We finished the milk." "Throw out the old spinach." | Proposes a `waste` or `manual` movement; adds to list if asked | `pantry.adjust` | pantry edit |
| Monthly stock check | "Start the stock check." "We still have two kilos of potatoes and half a bag of rice." | Opens this month's check, photo-first ("take photos of your pantry, fridge and freezer"); voice parses quantities into lines for confirm | `stock_check.start`, `stock_check.record` | pantry edit |
| Photo pantry set-up or check | "Let's set up my pantry from photos." "Take photos of the fridge." | Opens the guided camera; after reading, shows the review list. Nothing is saved until the member taps Save | `pantry_photo.start` | pantry edit |
| Mark bought | "We bought two kilos of rice and the milk." "I'm home, add what I bought." | Shows what will be added to the pantry (quantities editable, optional price); confirm restocks | `shopping.mark_bought` | shopping edit |
| Plan the month | "Plan December, braai on Fridays, quick suppers on Tuesdays." | Generates, validates and repairs the plan; shows a plan card; asks about needs-choice slots | `meals.generate_plan` | meals edit |
| Edit the plan | "Swap Wednesday for something with chicken." "Lock Friday's braai." "Mark's having the salad instead of chips." | Proposes the change; validator re-checks affected slots | `meals.swap_slot`, `meals.lock_slot`, `meals.set_variation` | meals edit |
| What's for dinner | "What's for supper tonight?" "What's in the lunchboxes this week?" | Reads the plan | `meals.read` (data-only) | meals view |
| Diet rules | "Mia is allergic to peanuts." "I don't eat mushrooms or olives." "What are Dad's food rules?" | Creates strict rules (asks for health-data consent the first time); re-validates plan and lists | `diet.add_rule`, `diet.list_rules` | meals manage for other members; any adult for their own rules |
| Diet change | "I'm starting keto from 1 January." "The whole family goes low-carb in February." | Creates dated diet profile; regenerates from the date | `diet.set_profile` | meals edit |
| Build lists | "Build the lists for December." "How much will week 2 cost?" | Builds meat, monthly, weekly lists through the AllergenGuard | `shopping.build_lists` | shopping edit |
| Add to list | "Add dishwasher tablets." "Put peanut butter on the list." | Adds through the guard; if blocked, says why | `shopping.add_item` | shopping edit |
| This week's shop | "What do I need to buy this week?" "Send the week 2 list to my WhatsApp." | Shows the weekly list and the running-low section; share sheet | `shopping.read`, `shopping.export` | shopping view |
| Running low answers | "We still have rice, the oil is low, the coffee is finished." | Answers the check section: adjusts stock, adds low and finished items | `shopping.answer_checks` | shopping edit |
| Scan a slip (Drop 2) | "Scan my Checkers slip." (camera) | Upload, extract, review card, confirm | `slips.scan`, `slips.confirm` | slips edit |
| Prices (manual prices in Drop 1, slips in Drop 2) | "What did we pay for chicken fillets last month?" "How much has milk gone up since September?" | Price history | `prices.lookup` (data-only) | slips view |
| Budget status (Drop 2) | "How much grocery money is left?" "Why are we over on groceries?" | Reads budget and actuals | `budget.read` | budget view |
| Change budget (Drop 2) | "Move R500 from eating out to groceries." "Cut streaming by R200 from January." "Undo that." | Before-and-after card, confirm, undo | `budget.move_allocation`, `budget.set_allocation`, `budget.undo` | budget manage |
| Set up budget (Drop 2) | "Set up a simple budget for us." "Our payday is the 25th." | Template by chat as proposals | `budget.setup` | budget manage |
| Family and access | "Add Liam to the family." (kid: name only) "Add my partner as an adult." "Only Mark and I can see the budget." "Turn off budgets for now." | Proposes member, permission or flag changes | `family.add_member`, `family.set_permission`, `family.set_feature` | owner |
| Remember a fact | "We shop at Checkers Sixty60 on Saturdays." | Saves a memory fact | `memory.save` | chat (any adult) |

## Refusals the AI must give (tested)

| Situation | Reply pattern |
| --- | --- |
| Member without budget view asks about money | "You don't have access to the budget in this household. {Owner name} can change that in Family." No figures, no hints ("you're over" is also a leak). |
| Item blocked by allergen | "I didn't add peanut butter: it contains peanuts and Mia has a peanut allergy." |
| Unknown allergen status in an allergy household | "I've put '{item}' in the allergen check tray. Someone needs to confirm its allergens before it can go on the list." |
| Kid-related account request ("give Liam a login") | "Kids don't get logins, invites or contact details yet. Liam is in the family by name, so his food rules still count." |
| Drop 2 feature before it ships (budget, slips) | "Budgets and slip scanning aren't switched on yet. I've noted it." |
| Phase 2 or 3 feature ("add rugby to the calendar") | "The calendar isn't available yet. I've noted it." (Saves a memory fact tagged for later; no fake feature.) |

## Voice specifics

- Recognition locale `en-ZA`, fallback `en-GB`. Expect Afrikaans food words (aartappels, uie, wors, boerewors, vleis) in the synonym list.
- Strip wake words and greetings ("Hey Arvi", "Morning Arvi") and common mishearings of "Arvi" (obi, orbi, harvey) before intent parsing, as in the Tradesman demo.
- Show the transcript; auto-send after 1.2 s of silence if the setting is on.
- Spoken replies: device text-to-speech, off by default, short (first sentence of the answer plus "I've put the details on screen").
