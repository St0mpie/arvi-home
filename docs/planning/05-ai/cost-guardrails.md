# AI cost guardrails

Target: **R30 or less per household per month** (beta measure). Earlier estimate: light R9, typical R25, heavy R56 per household per month (assumptions in the build plan Page); photo stock-taking adds roughly R1 to R3 a month in typical use (see below). Slips in Drop 2 add more. Recalculate once T-02 picks a provider.

| Guardrail | How |
| --- | --- |
| Data-only fast path | Lookups ("do we have X?", "what's for dinner?", prices) answered from SQL with a small intent parser; model only if unclear |
| Model routing | Small model for chat, extraction and repairs; larger model only for monthly plan generation if quality needs it |
| Prompt caching | Static system prompt and household rules block first, cached by the provider |
| Repair limit | Max 3 repair rounds per plan, failing slots only |
| Embeddings | Only for new memory facts and unmatched slip lines; cached per text |
| Metering | `ai_usage_daily` per household and model; estimated cost stored |
| Caps | Soft cap (warn owner, slow non-essential calls) and hard cap per day by plan; beta caps generous but logged |
| Speech | On-device first (free); server speech only if T-03 says so |
| Batching | Monthly plan and list builds run as background jobs |
| Photo stock-taking | About R0.04 a photo (estimate). Cap 25 photos per session and a monthly cap per household (150 proposed for beta). Downscale to about 1568 px. Small model first; larger model only when the member taps "Look again". Onboarding of about 20 photos is about R0.75; a monthly check of about 12 photos about R0.45 |
| Images | Photos deleted after extraction (D-016), so no storage cost or retention risk beyond minutes |
| Alerts | Daily report to Jeandre: top 5 households by cost; any household over R2 a day |
