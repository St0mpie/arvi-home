# Slip reading flow (Drop 2)

Slips are not needed to restock the pantry in Drop 1: photo stock-taking and mark bought (D-015) do that. When a slip is confirmed in Drop 2, lines that match items already marked bought in the same shopping trip (same product, within 3 days, quantity within 20 percent) are **reconciled**, not added again: the slip only attaches the price. Shelf photos use the same `ai.Provider.Vision` interface (`photo-stock-taking.md`).

Vision provider and OCR approach are open (T-04). Code against `ai.Provider.Vision`.

```mermaid
flowchart TD
  A[Photo or PDF] --> B[Upload to S3 with SSE; sha256]
  B -->|hash seen| X[Duplicate: show the earlier slip]
  B --> C[Vision model returns JSON: store, date, lines, discounts, VAT, total]
  C --> D[Sum check in Go: lines minus discounts equal total within 1 cent per line]
  D -->|mismatch or no total| E[Status review; highlight gap]
  D --> F[Match each line: store alias, then embedding, then ask]
  F --> G[Review card: unclear lines first]
  E --> G
  G --> H[Member confirms]
  H --> I[One transaction: purchase movements, price points, grocery actuals if budget on]
```

## Rules

- Long slips: several photos merged in order; overlapping lines de-duplicated by line text and amount.
- Loyalty discount lines ("Xtra Savings") are attached to the line above.
- Non-food lines on a grocery slip get no pantry movement; category from product.
- New products from slips start with allergen status `unknown`.
- Confidence below 0.8 or an unmatched line sets `needs_review`.
- Images never go to logs or third-party analytics. Only the vision call sees them.
- Fixtures: build 50 synthetic SA-style slip lines (Checkers, Pick n Pay, Woolworths, Spar formats) for tests. No real household slips in the repo.
