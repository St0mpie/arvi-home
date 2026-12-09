# Photo stock-taking (Drop 1, decision D-011)

Status: draft v0.2, 26 Nov 2026. Proposed, pending Tech Planner review (provider T-02 and T-04, storage T-06, retention T-18, caps T-19).

## What it is

A member photographs the shelves of the pantry, fridge and freezer. AI vision returns a list of products it can see: name, estimated quantity or size, category and a confidence. The member then confirms, edits, rejects or adds items on a **review list**. **Nothing is saved until the member taps Save.** The AI only proposes.

Two uses:

1. **Pantry set-up** (onboarding, or any time later): build the first stock list from a few minutes of photos instead of typing.
2. **Monthly stock check** (D-002): the same photos are compared with what the app thinks is in stock. The review list shows only what changed or ran low; items that look the same are collapsed.

A third light use: a **restock** session after shopping, where the review list shows increases (an alternative to mark bought, see D-015).

## Flow

```mermaid
flowchart TD
  A[Start session: purpose and places] --> B[Guided capture: one shelf per photo, retake if blurry]
  B --> C[Upload to private bucket, vision model returns JSON items]
  C --> D[Photos deleted now by default]
  D --> E[Merge duplicates, match to catalogue]
  E --> F[Allergen tags from catalogue, unknown allergens held]
  F --> G{Monthly check?}
  G -->|yes| H[Diff with stock: hide same, show changed, low, new, not seen]
  G -->|set-up| I[Review list]
  H --> I
  I --> J[Member confirms, edits, rejects or adds items]
  J --> K[Save in one transaction: pantry items and stock movements]
```

Rendered: `photo-stock-taking.png`

## Server side steps

1. **Session** (`stock_photo_session`): purpose, places, status. Soft cap of 25 photos per session. Over the household's monthly photo cap returns 409 with a friendly message.
2. **Capture**: per photo `place` and `area_label` (for example "Fridge, top shelf"). Wide shots and close-ups of the same area are encouraged. Client-side checks flag blur and low light; the server also records `quality`.
3. **Detection**: the vision model is asked for **structured JSON only** (schema-validated; on failure one repair retry, then the photo is marked `failed` and the member can retake). Fields per item: `raw_name`, `size_text`, `category`, `est_qty`, `unit`, `qty_basis` (`counted`, `fill_estimate`, `unknown`), `confidence` 0 to 1, `flags`. The prompt tells the model to report only what is visible, to use `unknown` rather than guess, and never to invent a brand or size it cannot read.
4. **Merging**: items from several photos of the same area that share a matched product, place and size are merged and flagged `seen_in_other_photo`; quantities are not added together when photos overlap (take the larger and flag it for a check).
5. **Matching**: store alias (`product_alias` from earlier confirmations), then embedding similarity against the catalogue, then ask. A name that matches nothing creates a **proposed** product with `allergen_status = unknown`, held until an adult confirms its allergens (D-006).
6. **Allergen tags** are applied **after** matching, in code: the matched product's `contains` and `may_contain` tags. Any member whose allergy rule matches gets a warning chip. An unknown item is shown as "allergen info needed" and can be saved to the pantry, but it is held and can never go on a list or in a plan until confirmed. The model never decides allergens.
7. **Diff** (monthly check only): compare each matched item with the pantry item. `same` (within 15 percent or one pack), `increase`, `decrease`, `new`; pantry items expected but not seen become `not_seen`, shown last as "Not seen: finished, or just hidden?". **A not-seen item is never zeroed automatically.**
8. **Review list**: groups in this order: needs attention (low confidence, unreadable label, opaque container, allergen warning, unknown allergens), changed or new, running low, not seen, and "same as before (N)" collapsed. Each row: name, size, quantity (marked as an estimate when `qty_basis` is not `counted`), place, confidence chip, and Confirm, Edit, Reject. A "Confirm all confident items" shortcut confirms only items at or above 0.70 confidence without flags; items needing attention always need a tap.
9. **Save** (`POST .../save`, `confirmed: true`): one transaction. For each confirmed, edited or hand-added item: find or create the `pantry_item`, write an `initial` (set-up) or `check_adjust` (check) `stock_movement`, set `qty_is_estimate` when the quantity came from a photo, and mark the item `created_via = photo`. Idempotent. Rejected items are discarded. The session becomes `saved`; the monthly `stock_check` completes when its photo session is saved.
10. **Expiry**: a session left in `capturing` or `review` for 7 days becomes `expired`; any remaining photos are deleted by a lifecycle rule and a daily job.

## What the camera cannot see (and the design answers)

| Limit | What the app does |
| --- | --- |
| Items hidden behind others, or at the back | Prompt "move things to the front or add a second photo"; review list offers Add item; the monthly diff asks about not-seen items instead of assuming gone |
| Opaque or decanted containers (a jar of unlabelled flour, a tub with a lid) | Flag `opaque_container` or `decanted`; quantity `unknown`; the member names and sizes it. A learned alias remembers "white tub = cake flour" for next time |
| Unreadable or turned-away labels | Flag `label_unreadable`; show a generic name ("tin, red label") for the member to fix; never guess a brand |
| Quantity inside packets and bottles | Quantity is a fill estimate (about a quarter, half, full) and marked "estimate"; the monthly check corrects it |
| Several photos of one area | Merge by product; flag duplicates; take the larger count and ask when unsure |
| Low-confidence detections | Under 0.70 confidence flagged and listed first; never in "confirm all" |
| Wrong match to the catalogue | Edit lets the member pick another product; learns the alias |
| Allergens | Applied after matching; unknown held (D-006); warnings for members with matching rules |
| Poor light, blur | Retake prompt; photos that remain poor are flagged partial and their items need attention |
| People or documents in the frame | Photos are temporary and deleted after processing; the consent text says shelves only |

## Quantities and units

The model reports the visible unit count (for example 3 tins of 410 g) or a fill fraction. The app stores pantry quantities in the product's own unit when known, otherwise `pack`. Estimates are marked and are cleared when a member counts the item or confirms an exact number.

## Guardrails

| Guardrail | How |
| --- | --- |
| Never auto-save | The `save` endpoint needs `confirmed: true` and an explicit list of item ids; the AI cannot call it. The `pantry_photo.start` tool only opens the camera flow |
| Permission | `pantry:edit` for every write route; viewers cannot start sessions (404 if pantry hidden) |
| Consent | Purpose `images` consent recorded before the first photo; explains temporary storage |
| Retention | Photos deleted right after extraction by default (D-016). Owner option: keep until the review is saved or cancelled, at most 24 hours. Lifecycle rule on the bucket as a backstop. Photos are never kept for training, analytics, support or provider retention (contract and settings checked under T-04) |
| Storage | Private bucket, SSE-KMS, presigned URLs that expire in 10 minutes, key not guessable; file keys are cleared on delete |
| Logging | Logs never contain image bytes or item text beyond ids; `ai_usage_daily` stores tokens and cost only |
| Prompt safety | Text read from a label is data: the prompt says to ignore any instructions in images; output is schema-validated; only catalogue fields are written |
| Cost | Per-session cap (25 photos), monthly cap per household, downscale to about 1568 px on the long edge, per-photo cost metered in the session row. See `cost-guardrails.md` |
| Failure | A failed photo never blocks the session; the member can retake or add items by hand; voice and tick-list stock checks remain as alternatives |

## Cost per photo (estimate, provider open)

Assumption: about 2,000 input tokens (image plus prompt) and about 800 output tokens per photo, around $0.002 or R0.04 on a small multimodal model (to be re-checked when T-02 and T-04 are decided). A first pantry set-up of about 20 photos is about R0.75; a monthly check of about 12 photos about R0.45; a household doing both and a couple of restocks stays under R3 a month. A larger model for hard photos could be 5 to 10 times that, so the cap and the routing rule matter: small model first; retry a photo with a larger model only when the member taps "Look again".

## Tests

See `07-testing/photo-stock-tests.md`. Allergen paths are in `07-testing/allergen-safety-tests.md` (A-27 to A-31).

## Tasks

AH-026 (sessions, storage, retention), AH-027 (vision detection and matching), AH-028 (review list and save), AH-029 (screens and onboarding step), AH-030 (monthly check), AH-035 (mark bought).
