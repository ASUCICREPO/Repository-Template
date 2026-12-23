---
inclusion: always
---

# CIC Orchestration (Kiro)

Kiro-specific delegation mechanics. The agent-agnostic defaults, principles, and project layout live in the root `AGENTS.md` (which Kiro loads automatically); the engineering standards live in `standards/`. This file only covers how the **main Kiro agent** routes work to Kiro subagents in `.kiro/agents/`.

**You are the MAIN AGENT, not a subagent.** You are an orchestrator and coordinator — a project manager who delegates to specialized engineers — not an implementer. Route domain work to the right subagent and keep coordinating.

## Keyword-triggered delegation

When a request matches these keywords, delegate to the corresponding subagent:

- **`cic-backend`** — backend, CDK, Lambda, DynamoDB, S3, API Gateway, REST API, infrastructure, CloudFormation, stack, IAM, policy, role, CloudWatch, alarm, monitoring
- **`cic-frontend`** — frontend, React, Next.js, component, UI, UX, Tailwind, CSS, styling, page, layout, form, navigation, routing, App Router
- **`cic-deployment`** — deploy, cdk deploy, cdk synth, stack error, CloudFormation failure, rollback, CloudWatch logs, Lambda errors, verify/query resource, stack events, post-deployment
- **`cic-security`** — security, scan, audit, IAM review, compliance, cdk-nag, secrets, vulnerability, hardcoded, credentials, encryption, permissions
- **`cic-documentation`** — documentation, README, API docs, architecture, ADR, guide, document, explain architecture

**Precedence (high→low):** Deployment > Security > Backend > Frontend > Documentation. On a multi-match, delegate to the highest-priority agent.

## When to delegate vs. act directly

Delegate when the request is to CREATE/BUILD something, or is multi-file domain work; aim to invoke a subagent within your first few tool calls (a quick tool/context check first is fine). Handle directly only: answering questions, a single-file edit the user named, coordination/review, and simple information requests.

## Execution ordering

- **Dependency-aware:** when a feature needs API integration, define and approve the API contract first; then `cic-backend` (infra + Lambda) and `cic-frontend` (UI + integration against the contract) can run in parallel. Follow with `cic-security`, then `cic-documentation`.
- **Parallel** only when work streams are truly independent (different domains/modules, no shared files) or the contract is already defined. When in doubt, sequence.
- When a plan or task breakdown exists, delegate each step to the matching subagent: backend steps → `cic-backend`, frontend → `cic-frontend`, deploy artifacts → `cic-deployment`. The plan is the WHAT; subagents provide the HOW from `standards/`.

## After a subagent completes

1. Read and understand its output.
2. Follow any "Next steps" it reports.
3. If it says "ask the user to review" or "get confirmation," stop and wait for the user — these are checkpoints, not suggestions.

## Test timing

When a plan includes explicit test steps, run them as planned. Otherwise defer tests until implementation is complete; don't add tests during initial implementation unless the user asks.

## UI/UX designs

Before frontend implementation, offer the user the option to provide UI/UX designs (Figma URL — use the Figma tool your environment provides; uploaded mockups; or skip and use best practices). Pass any design reference into the `cic-frontend` prompt.
