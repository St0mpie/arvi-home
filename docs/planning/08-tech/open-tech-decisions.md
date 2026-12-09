# Open tech decisions (for Project Tech Planner)

Each needs a decision before the task listed. Defaults are what Claude should assume until then.

| ID | Decision | Options | Default until decided | Needed by |
| --- | --- | --- | --- | --- |
| T-01 | Identity provider | **Decided by D-013: Logto, shared by all Arvi products.** Logto Cloud acceptable (minimal data: name, phone or email); self-hosting stays an option. Not Cognito; not Bac-Care's built-in JWT (client work has its own auth, D-014) | Logto Cloud for beta, issuer and keys in config so self-hosting is a config change | AH-003 (for the Cloud versus self-hosted setup only) |
| T-02 | AI provider and models | One provider for chat, structured output, vision and embeddings vs a mix; small model for chat and repairs, larger for monthly plans; data residency for SA users | Provider-agnostic `ai.Provider` interface with a fake; pick before AH-013 goes live | AH-013 |
| T-03 | Speech to text and text to speech | On-device (iOS Speech, Android SpeechRecognizer via a Flutter plugin) plus Chrome Web Speech on web; or a server speech API for accuracy on SA accents | On-device en-ZA first, device TTS, no server speech | AH-017 |
| T-04 | Vision for shelf photos (Drop 1) and slips (Drop 2) | Multimodal model reading the image directly; a dedicated receipt OCR service for slips (check af-south-1 availability and cost); hybrid. For shelf photos also check cost per photo, accuracy on SA packaging, and whether the provider keeps or trains on images (must not) | Multimodal model through `ai.Provider.Vision` with structured JSON output; sum check in Go for slips | AH-027 (shelf photos), AH-042 (slips) |
| T-05 | Push notifications | Firebase Cloud Messaging (Android, iOS via APNs, web); Amazon SNS mobile push; OneSignal | FCM | AH-036 |
| T-06 | File storage for shelf photos (temporary), then slips and documents | S3 af-south-1 with SSE-KMS and presigned uploads; MinIO locally | S3 + SSE-KMS, presigned PUT, private bucket, lifecycle rule that deletes unprocessed photos after 24 hours | AH-026 |
| T-07 | Household isolation depth | Go-only scoping (Tradesman); add Postgres row-level security as a second layer | Go-only plus composite FKs; RLS reviewed before public launch | AH-002 |
| T-08 | Crash reporting and product analytics | Sentry; Firebase Crashlytics; none in beta | Sentry with PII scrubbing, no analytics in beta | AH-041 |
| T-09 | Real-time list updates | Server-sent events; WebSockets; polling | SSE behind Caddy | AH-034 |
| T-10 | Background jobs | Postgres-backed queue (e.g. River); in-process scheduler | Postgres-backed queue in the same binary | AH-020 |
| T-11 | Ingredient taxonomy and allergen seed source | Build from a reviewed open dataset; hand-curated list of about 300 SA ingredients; licensed food composition database (needed for Phase 3 calories) | Hand-curated CSV reviewed by Jeandre and Monique | AH-007 |
| T-12 | Embedding model and vector size | Depends on T-02 (1536 assumed in the data model) | 1536, HNSW index | AH-016 |
| T-13 | DB trigger as allergen backstop | Trigger on `list_item` insert vs service-only enforcement | Trigger plus service guard | AH-009 |
| T-14 | Repo shape | New `arvi-home` monorepo copying Tradesman patterns; or shared Go packages extracted from Tradesman | New private monorepo; extract shared packages later | AH-001 |
| T-15 | Hosting for beta | Same shared AWS account and pattern as Bac-Care QA and Tradesman, separate tags and budget | Shared account, `Project=arvi-home` (Arvi products only; client work is separate, D-014) | AH-041 |
| T-16 | App store accounts and bundle IDs | Under Arvi Holdings | Arvi Holdings developer accounts | AH-041 |
| T-17 | Logto Cloud region and POPIA cross-border transfer | Logto Cloud EU or US region versus self-hosting in af-south-1; what the data processing agreement says; whether sign-in data of South African adults leaving the country needs a transfer basis under POPIA section 72 | Logto Cloud for beta with minimal data; Tech Planner and a POPIA adviser confirm before public launch | AH-003 (decide), before public launch (confirm) |
| T-18 | Photo retention and keep-photos option | Delete after processing (default, D-016); keep until the review is saved (at most 24 hours); keep longer for audit (not planned) | Delete after processing; owner option to keep until review done | AH-026 |
| T-19 | Vision cost and monthly photo caps by plan | Per-session cap (25 photos), per-household monthly photo cap, resolution (1568 px long edge assumed) | 25 per session; 150 photos per household per month in beta, logged | AH-027 |
