# Code Review Procedure

The agent-agnostic procedure for reviewing a repository made from this template for **code correctness**. Any coding agent runs the same procedure however the review is requested; the report lands as a file and the reviewer is invited to dig into specific findings afterward.

Pair with [`security-review.md`](./security-review.md) (security) and [`doc-review.md`](./doc-review.md) (docs + handoff readiness). The three are independent and can run in parallel; doc-review is most useful last.

## Principle: deterministic first, AI second

Run the project's real tooling first and report what it already catches; reserve agent judgment for what tools can't check (logic, design conformance, coverage adequacy). Optimize for **signal over recall** — a report full of low-severity nits buries the real issues and erodes trust. Be complete on high-severity findings; summarize the rest.

## Scope

Authored application code only:
- `backend/` — Lambda handlers (Python) and CDK constructs (TypeScript)
- `frontend/` — Next.js pages, components, hooks, lib
- Core docs — scanned only for leftover placeholders (see step 6)

Exclude `node_modules/`, `cdk.out/`, `.next/`, build output, `.salvage/`, `.agents/`, and generated files. State the scope at the top of the report.

## Procedure

### 1. Deterministic pass (run the real commands)
Run the project's actual build/test/lint and record failures as findings. Verify the current commands against `AGENTS.md`; by default:
- `cd backend && npm run build && npx cdk synth && npm test` (`cdk synth` also runs cdk-nag)
- `cd frontend && npm run build && npm test && npm run lint`

### 2. Logic tracing
Follow the core control and data flow of the code under review. Check edge cases (empty/boundary inputs, null/None, off-by-one, concurrency) and error paths. Confirm errors **fail closed** — handled, not silently swallowed.

### 3. Test-coverage adequacy
Judge coverage by **risk-weighted behavior**, not a line-coverage percentage. Ask: are business-critical paths and error paths tested? Are boundary values and failure modes exercised? Do tests pin concrete expected behavior (example-based) and, where a function has identifiable properties (round-trip, invariant, idempotence, oracle), general invariants too? A module at high line coverage with no error-path or boundary tests is inadequately covered.

### 4. Comment & documentation quality
Comments should explain **why** (non-obvious decisions), not restate the code. Flag stale comments that contradict the code, and over-commenting that adds noise. ADR comments should be one line, only for non-obvious choices (per `AGENTS.md`).

### 5. Design conformance
Compare the implementation against its stated design (design doc, API contract) and the template defaults in `AGENTS.md` and `standards/backend.md` / `standards/frontend.md` (CDK/TS IaC, Python Lambda, serverless-first, separation of concerns + least privilege). Flag deviations that lack the one-line ADR the template requires.

### 6. Leftover placeholders
Scan code and core docs for `TODO`, `FIXME`, `[INSERT_*]`, stubbed returns, `NotImplementedError`, commented-out blocks, and sample/demo values left in production paths.

## Report

Write a Markdown report to `.agents/reviews/code-review-YYYY-MM-DD.md` (append `-HHMM` if more than one runs the same day). `.agents/` is untracked by design — the report is not committed.

Structure (see [report format](#report-format)):
- **Summary** — scope reviewed, deterministic-pass result, finding counts by severity.
- **Findings** — Critical/High in full detail; Medium/Low collapsed to one-liners or an appendix.

### Report format
Each finding carries: a stable ID (`CR-001`, …), severity (**Critical / High / Medium / Low**), a one-line title, `file:line`, the evidence (the specific code excerpt), the impact (why it matters), and a concrete fix (the specific change, not "improve this"). Rank by user-visible/handoff impact: correctness bugs before style nits.

## Next steps (hand back to the reviewer)
End the report with a short "Next steps" that states the report's own path (it's untracked and easy to miss) and invites the reviewer to ask the agent about a specific finding ID to investigate interactively in the main chat.
