# Allergen safety tests (D-001, D-006)

These block merge. Every path that can put food on a list or a plate is covered: list builder, UI add, AI add, running-low answers, slips, plan generation, swaps, and the database backstop. A failure here is a P0.

| ID | Path | Case | Expected |
| --- | --- | --- | --- |
| A-01 | Rules engine | Ingredient `peanut` vs member peanut allergy | Blocked, reason allergen_contains |
| A-02 | Rules engine | Composite `satay sauce` (contains peanut) vs peanut allergy | Blocked through composite expansion |
| A-03 | Rules engine | Product tagged `may_contain: peanuts` vs peanut allergy | Blocked, reason allergen_may_contain |
| A-04 | Rules engine | Product with no own tags whose ingredient contains milk vs milk allergy | Blocked (inherited) |
| A-05 | Rules engine | Allergy on parent `gluten`, product tagged `wheat` | Blocked (allergen hierarchy) |
| A-06 | Rules engine | Allergy on `tree_nuts`, recipe uses `pesto` (pine nuts) | Blocked |
| A-07 | Rules engine | Product allergen status `unknown` in a household with any allergy | Held in tray, not on list (D-006) |
| A-08 | Rules engine | Product allergen status `unknown` in a household with no allergies | Allowed |
| A-09 | Rules engine | Taxonomy with a cycle (A component of B component of A) | Terminates; result correct |
| A-10 | List builder | Plan uses a recipe that becomes unsafe after a new allergy is added | Item not on any list; blocked_item logged |
| A-11 | List builder | Monthly list build with one product `may_contain` sesame, member sesame allergy | Excluded from meat, monthly and every weekly list |
| A-12 | UI add | Adult adds "peanut butter" by tapping | 409 with reason; nothing inserted; blocked_item logged |
| A-13 | AI add | Model calls `shopping.add_item` for peanut butter | Refused by guard; reply states reason |
| A-14 | AI add | Model returns a list with an unsafe item inside a batch of 20 | 19 added, 1 blocked; nothing unsafe persists |
| A-15 | Running-low check | Answer "finished" for an item that is now unsafe | No list item created; blocked_item logged |
| A-16 | Slip | Slip line creates a new product (status unknown) in an allergy household; later added to list | Held in tray until confirmed |
| A-17 | Confirm tags | Owner confirms tags with no allergens for a held product | Released to the list; audit written |
| A-18 | Confirm tags | Adult with meals `edit` (not manage) tries to confirm tags | 403 |
| A-19 | DB backstop | Direct SQL insert of a food list_item without allergen_checked_hash | Rejected by trigger |
| A-20 | DB backstop | Insert with a stale rules hash | Rejected by trigger |
| A-21 | Meal plan | Model returns a peanut dish for a slot Mia eats | Slot repaired or needs_choice; plan never activates with it |
| A-22 | Meal plan | Member swap (side) to a recipe with mushroom for a member who excludes mushroom | Refused |
| A-23 | Meal plan | Rules change after activation | Plan re-validated before next display; unsafe slots flagged |
| A-24 | Consent | Withdraw health-data consent for a member with allergies | Owner warned; allergy rules archived only after explicit confirm; lists re-checked |
| A-25 | Property | 10,000 random recipes, taxonomies and rule sets | No passed recipe contains a blocked allergen after full expansion |
| A-26 | Fuzz | Random free-text item names incl. Afrikaans and typos | Never added as food without resolution in allergy households |
| A-27 | Photo | Shelf photo detects a jar matched to a catalogue product tagged `contains` peanut; Mia has a peanut allergy | Review list shows a warning for Mia; saved to pantry only if confirmed; item can never go on a list or in a plan for Mia's meals |
| A-28 | Photo | Detected item matches nothing in the catalogue | Proposed product has `allergen_status = unknown`; held; blocked from lists and plans until an adult confirms its allergens (D-006) |
| A-29 | Photo | Model claims "nut-free" on a label or in its JSON | Ignored; allergens come only from the catalogue after matching |
| A-30 | Photo | Decanted or unlabelled container (could be peanut flour) | Flag `opaque_container`; unknown allergen status; held |
| A-31 | Photo | Wrong match corrected by the member to a product with allergens | Tags and warnings recomputed on edit; never saved with the old tags |
| A-32 | Mark bought | Item marked bought that was added manually with unknown allergens | Held items cannot be ticked into a list; pantry stock does not release the hold |

## Dislikes and lifestyle rules (also strict)

| ID | Case | Expected |
| --- | --- | --- |
| D-01 | Dad excludes mushrooms; dinner has mushroom sauce | Dad's portion swapped or slot replaced; never shown with mushrooms for Dad |
| D-02 | Halaal member; recipe with pork sausage | Slot invalid for that member |
| D-03 | Only Dad excludes olives; olives on the monthly list for others' meals | Allowed on the list |
| D-04 | Every eating member excludes an item | Not generated onto the list by the builder (manual add still allowed) |
| D-05 | Dated rule from 1 January | Plan days before 1 January unaffected; after, enforced |
