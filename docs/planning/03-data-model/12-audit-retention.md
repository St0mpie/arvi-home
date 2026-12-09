# 16. Audit log

`audit_log` [APPEND] records every sensitive change, with who did it (`actor_member_id`, null for system jobs), how (`via`: ui, ai or system), the table and row, and before and after values. Owners can read it in Family. It never stores image bytes, and the API never shows it to non-owners.

| Action | When |
| --- | --- |
| household.create, household.delete_requested, household.erased | Household lifecycle |
| member.add, member.role_set, member.archive, member.erase, primary_owner.transfer | Family changes |
| invite.create, invite.accept, invite.revoke | Invites (adults only) |
| feature.set, permission.set | Who sees what (D-003) |
| diet_rule.create, diet_rule.archive, diet_profile.set | Health data (no rule text in push or logs) |
| product.allergens_confirmed, allergen_tag.set | Allergen tray confirms (D-006) |
| list_item.blocked, list_item.removed_by_revalidation | Safety events (also in blocked_item) |
| ai_action.applied | Any change the AI proposed and a member confirmed |
| photo_session.saved, photo.deleted | Photo stock-taking (D-011, D-016) |
| consent.given, consent.withdrawn | POPIA consents |
| export.requested, export.downloaded, account.delete | POPIA requests |
| budget.allocation_changed, budget.undo [D2] | Budget changes (amounts only in before and after) |

Retention: 24 months, then deleted by a monthly job. [J?]

## 17. Data retention and deletion

### 17.1 Retention

Values marked [J?] are proposed and need Jeandre's OK before beta (Scope open item O-03). Shelf photo retention is approved (D-016, 26 Nov 2026).

| Data | Kept for | How it is removed |
| --- | --- | --- |
| Shelf photos (stock_photo, files) | Deleted right after extraction. Owner option: until the review is saved or cancelled, at most 24 hours (D-016) | Worker deletes the file and clears file_key; bucket lifecycle rule (24 hours) and a daily sweep as backstop |
| Photo sessions not finished | 7 days, then expired | Daily job; remaining files deleted |
| Photo review rows (stock_photo_item) | 90 days after the session is saved or expired [J?] | Daily job; the pantry keeps the result |
| Slip images (Drop 2) | 90 days [J?] | Lifecycle rule; extracted lines and prices stay |
| Voice audio | Never stored | Transcripts are stored as messages |
| Messages and conversations | Until the member deletes the thread or the household is deleted | Member delete; erase flow |
| Memory facts | Until deleted or superseded | Member delete in Settings |
| AI actions | 12 months [J?] | Monthly job |
| Notifications | 90 days [J?] | Monthly job |
| AI usage (ai_usage_daily) | 24 months (no personal data) | Monthly job |
| Invites | 30 days after use or expiry | Daily job |
| Devices and push tokens | Until sign-out, or 90 days unused | Sign-out; daily job |
| Audit log | 24 months [J?] | Monthly job (erase role) |
| Consent records | Life of the household; after erase, kept 12 months with names removed as proof of consent [J?] | Erase flow, then monthly job |
| Exports | 7 days | Lifecycle rule |
| Backups | 35 days rolling (7 days point-in-time recovery) [J?] | Backups roll off; erased data is gone from all backups within 35 days |
| Application logs | 30 days, no personal data | Log retention setting |

### 17.2 Deletion flows

| Flow | What happens |
| --- | --- |
| Delete household (primary owner, AH-PRIV-05) | Household archived at once and hidden from every member; files deleted at once; within 30 days the erase role deletes every household-owned row, children first, inside one transaction per household with arvi.erase set [J?]; app_user rows with no other household are erased; consent proof kept as above; backups roll off within 35 days |
| Delete my account (adult) | app_user erased; member row anonymised to "Former member" with user_id null; their private conversations deleted; household data stays with the household |
| Remove a member (owner) | Archive (default) keeps history. Erase deletes their diet rules, diet profiles and meal slot variations and anonymises the member row [J?] |
| Withdraw health-data consent | consent_record.withdrawn_at set; that member's diet rules and profiles archived with a clear warning that plans can no longer protect them |
| Withdraw images consent | Photo stock-taking switched off for that adult; any pending photos deleted |
| Delete a photo session | Files deleted, file keys cleared (check photo_deleted_no_key); session cancelled |

Deletes of append-only rows happen only inside the erase flow, run as the separate role `arvi_home_erase` with `SET LOCAL arvi.erase = 'on'` in the transaction; the triggers allow DELETE only then. Tested in PGlite during planning.


