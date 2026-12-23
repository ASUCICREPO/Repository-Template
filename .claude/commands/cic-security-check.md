---
description: Run a security review of the repository against CIC security standards.
---

The user has triggered a security review. Follow the canonical procedure in `standards/security-review.md` (repo root), auditing against `standards/security.md`.

Delegate the audit to the `cic-security` subagent (read-only): run the deterministic scanners first (cdk-nag via `cdk synth`, then ASH — installed from GitHub, not PyPI), then the agent-judgment pass (object-level authorization/IDOR, auth-gating, user enumeration, least privilege, prompt-injection boundaries). Write a severity-ranked Markdown report to `.agents/reviews/security-review-YYYY-MM-DD.md` (untracked), optionally keeping ASH's SARIF output as a sidecar. Point the user to the report and invite them to investigate a specific finding ID. After the review, ask whether to apply fixes; if yes, delegate to `cic-backend` or `cic-frontend`.
