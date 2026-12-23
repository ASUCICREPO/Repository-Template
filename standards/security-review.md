# Security Review Procedure

The agent-agnostic procedure for auditing a repository made from this template for **security**. It operationalizes the requirements in [`security.md`](./security.md) into a repeatable review any coding agent runs however the review is requested.

Pair with [`code-review.md`](./code-review.md) and [`doc-review.md`](./doc-review.md). Independent of them; can run in parallel.

## Principle: deterministic scanners first, AI residual second

Run the security tooling first (it catches IAM wildcards, secrets, known-vuln dependencies, misconfig), then use agent judgment for the logic-level issues scanners miss (object-level authorization, deny-by-default gating, prompt-injection boundaries). Optimize for signal over recall.

## Scope

- `backend/` — IAM/CDK policies, Lambda handlers, any Bedrock/AI integration, IaC
- `frontend/` — auth and CORS surfaces, any direct AWS calls
- Whole repo — secret scanning

The authoritative checklist is [`security.md`](./security.md). The OWASP mapping for human reviewers is in the security-baseline reference (OWASP Top 10 **2025** for web, OWASP LLM Top 10 **2025** for AI). **Verify the exact current OWASP category list and LLM Top 10 against owasp.org at review time** — editions change and the numbering shifts.

## Procedure

### 1. Deterministic scanners
- **cdk-nag** — run `cd backend && npx cdk synth` (runs `AwsSolutionsChecks`). Catches IAM wildcards, S3 public access, missing encryption, API Gateway gaps. Confirm cdk-nag is wired in and that any suppression carries an ADR reason.
- **ASH (Automated Security Helper)** — orchestrates Bandit, Semgrep, detect-secrets, Checkov, Grype, npm-audit under one CLI and emits SARIF. **Install from GitHub, not PyPI** — the PyPI package `automated-security-helper` is a *different* project. Pin the current release tag (verify the latest first):
  `uvx git+https://github.com/awslabs/automated-security-helper.git@<latest-version> --mode local`
- **Dependency SCA** — `npm audit` (frontend/CDK) and `pip-audit` (Lambda), if not already covered by ASH.

Record what the scanners flag before adding agent judgment.

### 2. AI residual pass (what scanners miss)
Against [`security.md`](./security.md):
- **Object-level authorization / IDOR** — does every handler that takes a resource ID verify the caller owns or may access it? (A logic check, not a scanner check.)
- **Auth-gating** — deny-by-default on every endpoint; server-side JWT validation (signature, expiry, audience, issuer); no wildcard CORS on authenticated endpoints.
- **User enumeration** — do auth/lookup responses leak whether an account exists (distinct errors, timing)?
- **Least privilege** — one narrowly-scoped role per function; no wildcard actions/resources; `bedrock:InvokeModel` scoped to specific model ARNs.
- **Prompt injection (if the project uses an LLM)** — system prompts kept separate from user and retrieved/tool content; tool/retrieved content treated as data, not instructions; model output never inserted into HTML/SQL/code unescaped; spend/usage bounded (guards against unbounded consumption and over-broad agent authority).
- **Secrets & encryption** — no hardcoded secrets; encryption at rest and TLS in transit; no secrets or PII in logs.

### 3. Rank findings
Use the priority order in [`security.md`](./security.md): Critical/High in production code → secrets exposure → IAM overpermission → encryption gaps → known-exploit dependency vulns → Medium → Low. Map each finding to its `security.md` section and, where useful, the OWASP ID.

## Report

Write a Markdown report to `.agents/reviews/security-review-YYYY-MM-DD.md` (untracked by design). **Optionally** keep the raw ASH SARIF/JSON as a sidecar next to it (`security-review-YYYY-MM-DD.sarif`) — it's free since ASH produces it and is machine-ingestible. Do not hand-synthesize SARIF for the AI-judgment findings.

Structure: summary with severity counts; Critical/High in full; Medium/Low collapsed. Each finding carries ID (`SEC-001`, …), severity (**Critical / High / Medium / Low**), title, `file:line`, evidence (code or the tool rule that fired), impact (mapped to a `security.md` section / OWASP ID), and a concrete fix. Down-rank or suppress likely false positives rather than listing everything.

## Next steps (hand back to the reviewer)
End with a "Next steps" that states the report path (untracked, easy to miss) and invites the reviewer to ask about a specific finding ID to investigate interactively.
