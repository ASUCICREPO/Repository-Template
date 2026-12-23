# CIC Subagents

Specialized AI agents for CIC project development.

Engineering standards are single-sourced in the root `standards/` directory; the `.kiro/steering/` files are thin pointers to them, and the root `AGENTS.md` holds the always-on defaults.

- Backend / frontend / security standards: `standards/backend.md`, `standards/frontend.md`, `standards/security.md`
- Kiro orchestration (delegation mechanics): `.kiro/steering/cic-orchestration.md`
- Kiro tool/Powers notes: `.kiro/steering/cic-tool-use-standards.md`

## Agents

| Agent | File | Purpose |
|-------|------|---------|
| cic-backend | `cic-backend.md` | CDK infrastructure, Lambda development, testing |
| cic-frontend | `cic-frontend.md` | Next.js frontend development and testing |
| cic-deployment | `cic-deployment.md` | Deployment verification, debugging, AWS resource querying |
| cic-security | `cic-security.md` | Security auditing and compliance (read-only) |
| cic-documentation | `cic-documentation.md` | Documentation updates (existing files only) |
| cic-code-reviewer | `cic-code-reviewer.md` | Code-correctness review (read-only) |
| cic-doc-reviewer | `cic-doc-reviewer.md` | Documentation + handoff-readiness review (read-only) |

## Key Rules (All Agents)

- No summary/checklist/deployment markdown files — only real code and existing docs
- Minimal ADR comments — one line, only for non-obvious decisions
- Scope discipline — implement only what's asked, nothing more

## Workflow Patterns

### New Project
1. **cic-backend** → Implement backend tasks
2. **cic-frontend** → Implement frontend tasks
3. **cic-security** → Security audit
4. **cic-documentation** → Update project docs

### Full-Stack Feature
1. Define and approve the API contract
2. **cic-backend** + **cic-frontend** (parallel) → Infrastructure + Lambda + React components + API integration
3. **cic-deployment** → `cdk deploy`, verify resources, debug stack errors
4. **cic-security** → Scan for IAM/secrets/encryption issues
5. **cic-documentation** → Update existing docs

### Deployment & Debugging
1. **cic-deployment** → Deploy, check CloudFormation events
2. **cic-deployment** → On failure: CloudWatch logs, root cause
3. **cic-backend** → Fix code issues
4. **cic-deployment** → Re-deploy and verify

### Security Audit
1. **cic-security** → cdk-nag + ASH scans, report findings
2. **cic-backend** → Apply remediations
3. **cic-security** → Re-scan to verify

### Full Review (pre-handoff)
The three review subagents are read-only and independent — run them in parallel, then act on the reports in `.agents/reviews/`:
1. **cic-code-reviewer** → `standards/code-review.md`
2. **cic-security** → `standards/security-review.md`
3. **cic-doc-reviewer** → `standards/doc-review.md` (best last — checks docs against the reviewed code)
