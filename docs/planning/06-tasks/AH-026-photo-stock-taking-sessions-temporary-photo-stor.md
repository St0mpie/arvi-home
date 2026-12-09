# AH-026: Photo stock-taking: sessions, temporary photo storage and retention

**Drop:** 1  
**Milestone:** M4 Pantry and photo stock-taking  
**Depends on:** AH-024, AH-013  
**Read first:** `05-ai/photo-stock-taking.md`, `03-data-model/05-pantry-stock.md`  
**Requirements:** AH-PHOTO-01, AH-PHOTO-02, AH-PHOTO-11, AH-PHOTO-12, AH-NFR-03, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

Members can start a photo session, upload several photos per area, and the photos disappear after they have been read.

## Scope

- Migrations: `stock_photo_session`, `stock_photo`, `stock_photo_item`; add `photo_stock_enabled` and `keep_photos_until_review_done` to `pantry_settings`
- Endpoints in `04-api/endpoints.md#photo-stock-taking` for create session, upload photo (multipart or presigned PUT, T-06), list, cancel
- Client-side resize (long edge 1568 px, JPEG quality 80) and server-side validation (type, size, at most 25 photos per session)
- S3 private bucket with SSE-KMS; the key is stored only in `stock_photo.file_key`
- Retention worker: images deleted as soon as extraction finishes; if the owner chose keep-until-review, deleted when the review is saved or cancelled and at most 24 hours after upload; also deletes anything stuck `uploaded` after 24 hours
- Quality hints (blurry, dark, partial view) from basic image checks before the vision call

## Acceptance criteria

- [ ] Sessions need `pantry:edit`; hidden pantry returns 404
- [ ] No image survives its `delete_after` (checked by a test with a fake clock)
- [ ] Cancelling a session deletes its photos at once
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-026: Photo stock-taking: sessions, temporary photo storage and retention`, with a summary of what changed and where

## Tests to write

- Retention tests: default delete after processing, keep-until-review, 24-hour cap, cancel
- Permission tests for every photo endpoint
- Duplicate photo (same sha256) detected

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
