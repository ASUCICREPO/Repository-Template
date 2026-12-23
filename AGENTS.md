# AGENTS.md — ASU AI CIC Project Template

Shared, always-on guidance for any coding agent working in this repository (Kiro, Claude Code, Codex, Cursor, and others). It holds the agent-agnostic core: the hard requirement, the defaults, and the working principles. Deeper, situational guidance lives in [`standards/`](./standards/); agent-specific configuration lives in each agent's own tree (`.kiro/`, `.claude/`, `.codex/`). Keep this file short — it loads on every interaction.

This repository is a **template** for ASU Cloud Innovation Center (CIC) projects: AWS-backed, serverless-first proofs of concept and MVPs, built in our environment and handed off to the customer (and/or open-sourced in ASUCICREPO). Write everything so it is clean to hand off.

## The one hard requirement

**The architecture must be AWS-based.** This is non-negotiable (it reflects how the CIC is funded). Every other choice below is a default, not a mandate.

## Defaults (adapt to the project; document any deviation as a one-line ADR)

Deviate only when the project genuinely needs it, and record why. The first two are the firmest — deviating from them needs strong justification.

- **IaC: AWS CDK in TypeScript.** Firmest default.
- **Lambda handlers: Python.** Firmest default (another runtime needs a documented reason, e.g. a library only available elsewhere).
- **Compute: serverless-first.** Reach for serverful resources (EC2, ECS, etc.) only when a requirement can't be met serverlessly.
- **Frontend: Next.js (App Router).**
- **Frontend hosting: CloudFront + S3** (static assets from a private bucket behind CloudFront). Choose a server-capable host only when the project needs SSR.

## Working principles

**Stay current — treat your training data as potentially stale.** The AWS and web ecosystem moves faster than any model's training data. Before selecting or implementing a service, verify its current capabilities, limits, supported versions, and pricing shape against live documentation rather than memory. Prefer newer or less familiar services when they fit the project better, and verify them too. If a current-docs finding changes the approach, surface it to the user rather than silently following a dated assumption.

**Use your tools before you build.** Pull current docs and reference material through the tools available in your environment (MCP servers such as AWS knowledge/documentation and library-docs servers; Kiro users also have Powers). Tools are for design, not just debugging. See [`standards/tool-use.md`](./standards/tool-use.md).

**Patterns over service lock-in.** This template captures general patterns of best practice, not fixed recipes for specific services. Where a service is named, treat it as an example of a pattern, not a requirement.

**Security and least privilege by default.** No wildcard IAM actions or resources; one narrowly-scoped role per function; secrets in Secrets Manager / SSM (never in code or logs); encryption at rest and TLS in transit; validate input at trust boundaries. See [`standards/security.md`](./standards/security.md).

**Scope discipline.** Implement what is asked, nothing more. Don't create summary/checklist markdown files as a side effect of doing work. Keep ADR comments to one line, only for non-obvious decisions.

## Project layout

- `backend/` — AWS CDK app (TypeScript) and Lambda handlers (Python).
- `frontend/` — Next.js (App Router) application.
- `docs/` — customer-facing handoff documentation (see each template file).
- `standards/` — engineering standards and patterns that agents follow (backend, frontend, security, reviews, tool use).
- `.kiro/`, `.claude/`, `.codex/` — per-agent configuration (subagents, skills, MCP, scoped rules). These reference the shared standards rather than restating them.

## Build, test, deploy

- Backend: `cd backend && npm run build` · `cdk synth` (runs cdk-nag) · `npm test` · `cdk deploy`
- Frontend: `cd frontend && npm run dev` · `npm run build` · `npm test` · `npm run lint`
- Root deploy/destroy scripts handle full provisioning and teardown (see `deploy`/`destroy` and the deployment guide).

## Delegation (when your environment supports it)

If your environment provides specialized subagents (e.g. Kiro and Claude Code subagents for backend, frontend, security, deployment, documentation), route domain work to the matching one and keep the top-level agent coordinating. If it doesn't (e.g. Codex, Cursor), apply the relevant `standards/` directly. Agent-specific delegation mechanics live in each agent's own tree.

## Verification standards

A repository made from this template is reviewed against three documented, agent-agnostic procedures. Follow them however a review is requested, regardless of which agent or mechanism triggers it:

- **Code correctness** — [`standards/code-review.md`](./standards/code-review.md)
- **Security** — [`standards/security-review.md`](./standards/security-review.md)
- **Documentation & handoff readiness** — [`standards/doc-review.md`](./standards/doc-review.md) (run last)

The three are independent and may run in parallel. Each runs its deterministic tooling first, then an agent-judgment pass, and writes a severity-ranked Markdown report to the untracked `.agents/reviews/` directory (`<review>-YYYY-MM-DD.md`), ending with an invitation for the reviewer to investigate specific findings interactively. `.agents/` is gitignored by design, so reports are not committed — point the reviewer to the report path.
