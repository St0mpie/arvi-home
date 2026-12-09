# Arvi Home: Phase 1 planning folder

This folder is what Claude Code builds Arvi Home Phase 1 from. Same approach as Bac-Care: the plan lives in Markdown in the repo, `CLAUDE.md` sets the rules, and the work is split into small numbered tasks.

Version 1.0, 26 Nov 2026. The v0.2 plan was approved by Jeandre on 26 Nov; this version adds the full **Scope v1.0** (`01-product/scope.md`, with requirement IDs) and **Data Model v1.0** (`03-data-model/`, with a proposed `schema.sql`). Decisions D-001 to D-016 apply; D-015 (mark bought) and D-016 (shelf photos deleted after processing) were approved on 26 Nov.

## Set-up (Sunday evening, about 15 minutes before coding)

1. Create a new private repo, e.g. `arvi-home` (Jeandre does this; no agent creates it).
2. Copy `CLAUDE.md` to the repo root.
3. Copy everything else in this folder to `docs/planning/` in the repo (including `design/`).
4. Open the repo in VS Code and start Claude Code.
5. First prompt: "Read CLAUDE.md and docs/planning/README.md. Then plan AH-001 from docs/planning/06-tasks. List the files you will create and wait for my OK."

## Order to read and work

| Step | Read | Why |
| --- | --- | --- |
| 1 | `CLAUDE.md` | Rules, invariants, stack |
| 2 | `01-product/` | `scope.md` (Scope v1.0, requirement IDs), vision, Phase 1 summary, personas, decisions log |
| 3 | `02-design/` and `design/` | UX principles, sidebar map, screen list mapped to the PNGs, chat and voice intents |
| 4 | `03-data-model/` | Data Model v1.0: every table and field, tenancy, constraints (allergen safety net), retention, seed, migration order, ER diagrams, proposed `schema.sql` |
| 5 | `04-api/` | Endpoints per module with the permission each needs, and the permission model |
| 6 | `05-ai/` | AI tools, rule enforcement, photo stock-taking, slip reading (Drop 2), budget nudges (Drop 2), cost guardrails |
| 7 | `06-tasks/` | 51 tasks in build order (AH-001 to AH-051): Drop 1 is AH-001 to AH-041, Drop 2 is AH-042 to AH-051. Each lists the requirement IDs it delivers. Do them one at a time |
| 8 | `07-testing/` | Test plan, allergen safety, permission and photo stock-taking suites, empty states, beta plan |
| 9 | `08-tech/` | Stack (**proposed, pending Project Tech Planner review**) and open tech decisions |

## Working rhythm with Claude

- One task per session, one PR per task. Ask Claude to plan first, then write tests first for anything safety-related.
- Tick the acceptance boxes in the PR description.
- Schema changes beyond the task need Jeandre's OK. Never merge to `main` without Jeandre's go-ahead.
- When a decision is made, add it to `01-product/decisions-log.md` in the same PR.

## Folder map

```
planning/
├── README.md                  this file
├── CLAUDE.md                  goes to the repo root
├── 01-product/                scope (v1.0, requirement IDs), vision, phase1-scope, personas, decisions-log
├── 02-design/                 ux-principles, sidebar-map, screen-list, chat-voice-intents
├── design/                    15 concept PNGs (page-01 to page-15)
├── 03-data-model/             README (v1.0), 8 area files (53 tables), enums, relationships, indexes and constraints, audit and retention, seed, migration order, full ER diagram, schema.sql (proposed), diagrams/
├── 04-api/                    endpoints, permissions
├── 05-ai/                     ai-tools, rule-enforcement, photo-stock-taking, slip-reading, budget-nudges, cost-guardrails
├── 06-tasks/                  README (index) + AH-001 to AH-051
├── 07-testing/                test-plan, allergen-safety-tests, permission-tests, photo-stock-tests, empty-states, beta-test-plan
└── 08-tech/                   stack-proposed, open-tech-decisions
```

Word versions, next to this folder: `Arvi-Home-Scope-v1.0.docx` and `Arvi-Home-Data-Model-v1.0.docx` (same content as `01-product/scope.md` and `03-data-model/`), and the approved plan `Arvi-Home-Phase1-Plan.docx` (v0.2).
