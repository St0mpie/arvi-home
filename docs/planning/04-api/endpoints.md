# API endpoints (Phase 1)

REST + JSON, base path `/v1`. All household routes are `/v1/households/{hid}/...`; the member is resolved from the token and `hid`. **Every route declares a permission** `feature:level` in the route registry (AH-006); route registry tests also cover the photo and mark-bought routes; a test fails if one is missing. Responses never include fields from features the caller cannot view.

Status codes: 401 not signed in; 404 not a member, or feature not viewable (do not reveal existence); 403 viewable but level too low; 409 rule or state conflict (e.g. allergen block) with a structured reason; 422 validation.

## Auth

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| GET | `/v1/me` | signed in | User, households and member roles |
| POST | `/v1/dev/login` | dev builds only | Removed from production builds |

Sign-in itself happens in Logto; the API only verifies the Logto token (D-013). Adults only: no endpoint creates a login for a kid.

## Family (households, members, invites, flags, permissions)

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| POST | `/v1/households` | signed in | Creator becomes primary owner; requires privacy notice version |
| GET | `/v1/households/{hid}` | family:view | |
| PATCH | `/v1/households/{hid}` | owner | Name, timezone, budget month start day |
| GET | `/v1/households/{hid}/members` | family:view | Kids' diet rules visible with meals:view |
| POST | `/v1/households/{hid}/members` | owner | Role owner, adult or kid; helper rejected. A kid body accepts only `display_name` (and optional `default_portion_factor`); any contact field returns 422 |
| PATCH | `/v1/households/{hid}/members/{mid}` | owner | Role changes; primary owner protected |
| DELETE | `/v1/households/{hid}/members/{mid}` | owner | Archives; primary owner protected |
| POST | `/v1/households/{hid}/members/{mid}/invite` | owner | Link or QR or email; adults and owners only; kid rows return 422 |
| POST | `/v1/invites/accept` | signed in | Token in body |
| GET | `/v1/households/{hid}/features` | family:view | Enabled flags |
| PUT | `/v1/households/{hid}/features/{code}` | owner | Enable or disable; audited |
| GET | `/v1/households/{hid}/members/{mid}/permissions` | owner, or self | Effective levels per feature |
| PUT | `/v1/households/{hid}/members/{mid}/permissions/{code}` | owner | Set override; audited |
| GET | `/v1/households/{hid}/me/permissions` | signed-in member | What the app uses to build the sidebar |
| POST | `/v1/households/{hid}/consents` | owner or adult | Health data, child data, voice, slips |
| GET | `/v1/households/{hid}/audit` | owner | Paged |
| GET | `/v1/households/{hid}/safety-log` | owner | Blocked items |
| POST | `/v1/households/{hid}/export` | primary owner | Async; download link |
| DELETE | `/v1/households/{hid}` | primary owner | Erase flow with confirmation phrase |

## Diet rules and food reference

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| GET | `/v1/allergens` | signed in | Reference list |
| GET | `/v1/households/{hid}/ingredients?q=` | meals:view | Global plus household |
| POST | `/v1/households/{hid}/ingredients` | meals:edit | Household ingredient |
| GET | `/v1/households/{hid}/products?q=` | shopping:view | |
| POST | `/v1/households/{hid}/products` | shopping:edit | Allergen status starts `unknown` |
| PUT | `/v1/households/{hid}/products/{pid}/allergens` | meals:manage | Confirms tags; sets `verified`; releases held items |
| GET | `/v1/households/{hid}/members/{mid}/diet-rules` | meals:view, or self | |
| POST | `/v1/households/{hid}/members/{mid}/diet-rules` | meals:manage, or self | Needs health_data consent for allergies |
| DELETE | `/v1/households/{hid}/members/{mid}/diet-rules/{rid}` | meals:manage, or self | Archives |
| POST | `/v1/households/{hid}/members/{mid}/diet-profiles` | meals:manage, or self | Dated |
| POST | `/v1/households/{hid}/rules/check` | meals:view | Dry-run: is this recipe or product safe for these members? Used by the app and tests |

## Chat and AI

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| GET | `/v1/households/{hid}/conversations` | chat:edit | Own threads only |
| POST | `/v1/households/{hid}/conversations/{cid}/messages` | chat:edit | SSE stream of reply, cards and tool events |
| GET | `/v1/households/{hid}/ai-actions?status=proposed` | chat:edit | Own proposals plus those the member may confirm |
| POST | `/v1/households/{hid}/ai-actions/{aid}/confirm` | the tool's feature and level | Re-checked at confirm time |
| POST | `/v1/households/{hid}/ai-actions/{aid}/reject` | chat:edit | |
| GET | `/v1/households/{hid}/memory?q=` | chat:edit | Filtered by feature permission |
| DELETE | `/v1/households/{hid}/memory/{fid}` | owner, or the member who created it | |

## Meals

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| GET/POST | `/v1/households/{hid}/recipes` | meals:view / meals:edit | |
| GET/PATCH | `/v1/households/{hid}/recipes/{rid}` | meals:view / meals:edit | |
| GET/PUT | `/v1/households/{hid}/meal-settings` | meals:view / meals:manage | |
| POST | `/v1/households/{hid}/meal-plans` | meals:edit | Async generate; returns plan id |
| GET | `/v1/households/{hid}/meal-plans?period=` | meals:view | Only `active` plans, or drafts for meals:edit |
| GET | `/v1/households/{hid}/meal-plans/{id}` | meals:view | Includes validation report |
| POST | `/v1/households/{hid}/meal-plans/{id}/activate` | meals:edit | Fails unless validator passed with current rules hash |
| PATCH | `/v1/households/{hid}/meal-slots/{sid}` | meals:edit | Swap, lock, status; re-validated |
| PUT | `/v1/households/{hid}/meal-slots/{sid}/members/{mid}` | meals:edit | Portion and swap |
| POST | `/v1/households/{hid}/meal-slots/{sid}/cooked` | meals:edit | Triggers auto-deduct |

## Pantry

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| GET | `/v1/households/{hid}/pantry` | pantry:view | Filters: place, low, expiring |
| GET | `/v1/households/{hid}/pantry/lookup?q=` | pantry:view | "Do we have X?" |
| POST | `/v1/households/{hid}/pantry` | pantry:edit | Add item |
| POST | `/v1/households/{hid}/pantry/{iid}/movements` | pantry:edit | manual, waste |
| GET | `/v1/households/{hid}/pantry/{iid}/movements` | pantry:view | Ledger |
| GET/PUT | `/v1/households/{hid}/pantry-settings` | pantry:view / pantry:manage | |
| POST | `/v1/households/{hid}/stock-checks` | pantry:edit | Start this month's check; `method` photo, voice or list |
| PATCH | `/v1/households/{hid}/stock-checks/{id}/lines/{lid}` | pantry:edit | Counted quantity |
| POST | `/v1/households/{hid}/stock-checks/{id}/complete` | pantry:edit | Writes adjustments |

## Photo stock-taking

Nothing is written to the pantry until `save`. Photos are temporary (D-016). All need `pantry:edit` unless noted.

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| POST | `/v1/households/{hid}/pantry/photo-sessions` | pantry:edit | Body: `purpose` (`pantry_setup`, `monthly_check`, `restock`), `places`, optional `stock_check_id`. 409 if photo stock-taking is switched off or the household is over its monthly photo cap |
| POST | `/v1/households/{hid}/pantry/photo-sessions/{id}/photos` | pantry:edit | Multipart or presigned upload; `place`, `area_label`. Returns quality hints. At most 25 per session |
| DELETE | `/v1/households/{hid}/pantry/photo-sessions/{id}/photos/{pid}` | pantry:edit | Remove a photo before processing |
| POST | `/v1/households/{hid}/pantry/photo-sessions/{id}/process` | pantry:edit | 202, async vision and matching; photos deleted when done (unless the owner chose keep-until-review) |
| GET | `/v1/households/{hid}/pantry/photo-sessions/{id}` | pantry:view | Status and review list: needs-attention group, confident group, `same` hidden by default; allergen warnings and held allergen status per item |
| PATCH | `/v1/households/{hid}/pantry/photo-sessions/{id}/items/{iid}` | pantry:edit | Edit name, quantity, unit, place, matched product; or `reject` |
| POST | `/v1/households/{hid}/pantry/photo-sessions/{id}/items` | pantry:edit | Add an item by hand |
| POST | `/v1/households/{hid}/pantry/photo-sessions/{id}/answers` | pantry:edit | Answer "not seen" items: `finished`, `still_have` (with quantity) or `skip` |
| POST | `/v1/households/{hid}/pantry/photo-sessions/{id}/save` | pantry:edit | Body: `confirmed: true` and the item ids being confirmed. One transaction; writes `initial` or `check_adjust` movements; idempotent. Only confirmed, edited or hand-added items are saved |
| DELETE | `/v1/households/{hid}/pantry/photo-sessions/{id}` | pantry:edit | Cancel; deletes any remaining photos |
| GET | `/v1/households/{hid}/pantry/photo-sessions?status=` | pantry:view | History (text only; photos are gone) |
| PUT | `/v1/households/{hid}/pantry-settings` | pantry:manage | `photo_stock_enabled`, `keep_photos_until_review_done` |

## Shopping

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| POST | `/v1/households/{hid}/shopping-lists/build` | shopping:edit | From plan period; through AllergenGuard |
| GET | `/v1/households/{hid}/shopping-lists?period=` | shopping:view | |
| GET | `/v1/households/{hid}/shopping-lists/{lid}` | shopping:view | Items plus check section |
| GET | `/v1/households/{hid}/shopping-lists/{lid}/stream` | shopping:view | SSE live updates |
| POST | `/v1/households/{hid}/shopping-lists/{lid}/items` | shopping:edit | Guarded; 409 with reason when blocked |
| PATCH | `/v1/households/{hid}/list-items/{id}` | shopping:edit | Tick, qty |
| PATCH | `/v1/households/{hid}/list-checks/{id}` | shopping:edit | still_have, running_low, finished |
| POST | `/v1/households/{hid}/shopping-lists/{lid}/bought` | shopping:edit | Mark bought: items with `bought_qty` and optional price; confirms and writes `purchase` movements; refuses items already bought |
| PATCH | `/v1/households/{hid}/list-items/{id}/bought` | shopping:edit | Single item mark bought or undo (reversal movement) |
| GET | `/v1/households/{hid}/shopping-lists/{lid}/export?format=sixty60` (or `text`) | shopping:view | |
| GET | `/v1/households/{hid}/allergen-tray` | shopping:view | Items held for an allergen check |

## Slips and prices (Drop 2)

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| POST | `/v1/households/{hid}/receipts` | slips:edit | Multipart; returns id; extraction async |
| GET | `/v1/households/{hid}/receipts` | slips:view | Gallery |
| GET | `/v1/households/{hid}/receipts/{id}` | slips:view | Lines; budget category only with budget:view |
| PATCH | `/v1/households/{hid}/receipt-lines/{id}` | slips:edit | Fix product, qty, pantry flag |
| POST | `/v1/households/{hid}/receipts/{id}/confirm` | slips:edit | Pantry, prices, grocery actuals in one transaction |
| DELETE | `/v1/households/{hid}/receipts/{id}/image` | slips:edit | Removes the image; lines stay |
| GET | `/v1/households/{hid}/prices?product=` | shopping:view | History (manual prices in Drop 1, slips added in Drop 2) |

## Budget (Drop 2)

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| GET | `/v1/households/{hid}/budget` | budget:view | Sections, categories, this month planned vs actual |
| POST | `/v1/households/{hid}/budget` | budget:manage | Create from template |
| POST/PATCH | `/v1/households/{hid}/budget/categories` | budget:manage | |
| POST | `/v1/households/{hid}/budget/changes` | budget:manage | Propose and apply with confirm; scope |
| POST | `/v1/households/{hid}/budget/changes/{id}/undo` | budget:manage | Reversing change |
| GET | `/v1/households/{hid}/budget/changes` | budget:view | History |

## Today, notifications, devices

| Method | Path | Permission | Notes |
| --- | --- | --- | --- |
| GET | `/v1/households/{hid}/today` | today:view | Cards filtered per feature; budget card only in Drop 2 |
| GET | `/v1/households/{hid}/notifications` | signed-in member | Own only |
| POST | `/v1/devices` | signed in | Push token |
| GET/PUT | `/v1/households/{hid}/reminders` | owner | Weekly shop day, stock check day |
