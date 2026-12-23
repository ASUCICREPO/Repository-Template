---
description: Run a code-correctness review of the repository against CIC standards.
---

The user has triggered a code review. Follow the canonical procedure in `standards/code-review.md` (repo root) exactly: run the deterministic pass (build, `cdk synth`, tests, lint) first, then trace core logic, judge test-coverage adequacy, check comment quality, confirm design conformance, and scan for leftover placeholders. Write a severity-ranked Markdown report to `.agents/reviews/code-review-YYYY-MM-DD.md` (untracked), then point the user to it and invite them to ask about a specific finding ID to investigate interactively.
