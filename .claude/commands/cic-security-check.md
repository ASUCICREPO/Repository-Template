---
description: Run a security review of the repository against CIC security standards.
---

The user has triggered a security review. Follow the canonical procedure in `standards/security-review.md` (repo root), auditing against `standards/security.md`.

Delegate the audit to the `cic-security` subagent (read-only). Have it determine scope, run the appropriate scans (e.g. cdk-nag, ASH) and code analysis, and report findings prioritized by severity (Critical → High → Medium → Low) with remediation guidance. After the review, ask the user whether to apply fixes; if yes, delegate fixes to `cic-backend` or `cic-frontend`.
