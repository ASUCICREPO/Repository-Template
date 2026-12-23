<!-- ⚠️ DELETE THIS FILE BEFORE HANDOFF. It is internal CIC developer documentation
     about the template and is not part of the delivered project. Remove it during the
     final docs pass, before the repo is handed to the customer or published. -->

> **⚠️ Internal — delete before handoff.** This is CIC developer documentation about the
> template itself, not part of the delivered project. Remove it during the final docs pass
> before the repo is handed to the customer or published to ASUCICREPO.

# Getting Started (for CIC developers)

This is the developer's guide to the **template itself** — how the repo is wired for AI coding agents and where things live. (The root [`README.md`](./README.md) is a *template* for the final project's handoff documentation, not a guide to this repo.)

## What this repo is

A starting point for ASU CIC projects: an AWS serverless backend (CDK in TypeScript, Python Lambda) and a Next.js frontend, with shared, agent-agnostic guidance so any coding agent can work on it consistently. Defaults and the one hard requirement (AWS) are in [`AGENTS.md`](./AGENTS.md); engineering standards are in [`standards/`](./standards/).

## Where things live

| Path | What it is |
|------|------------|
| `AGENTS.md` | **Start here.** Always-on, agent-agnostic core: the AWS hard requirement, the defaults (CDK/TS, Python Lambda, serverless-first, Next.js, CloudFront+S3) and their firmness, the "verify current docs, don't trust training data" principle, project layout, and build/test/deploy commands. |
| `standards/` | The single source of truth for engineering guidance — `backend.md`, `frontend.md`, `security.md`, opt-in patterns (`bedrock.md`, `rag.md`, `api-gateway.md`, `frontend-streaming.md`, `frontend-aws.md`), `tool-use.md`, and the review procedures (`code-review.md`, `security-review.md`). Per-agent configs reference these rather than restating them. |
| `.kiro/` | Kiro config: thin steering pointers, subagents (`agents/`), MCP servers (`settings/mcp.json`). |
| `.claude/` | Claude Code config: subagents (`agents/`), skills (`skills/`), slash commands (`commands/`), settings. |
| `.codex/` | Codex config: MCP servers (`config.toml`). |
| `.mcp.json` | Claude Code's MCP server list (same catalog as the others). |
| `backend/`, `frontend/` | The application scaffold. |
| `docs/` | Customer-facing handoff docs (templates to fill in per project). |
| `deploy.sh`, `destroy.sh`, `buildspec.yml` | Deployment tooling (see below). |

## How each agent uses the repo

All agents share `AGENTS.md` and the `standards/` bodies; they differ only in the structured extras (subagents, skills, scoped rules).

- **Kiro** — reads `AGENTS.md` and `.kiro/steering/` automatically. Delegates domain work to the subagents in `.kiro/agents/` (backend, frontend, security, deployment, documentation). MCP servers in `.kiro/settings/mcp.json`; Kiro Powers are an optional convenience layered on the same capabilities.
- **Claude Code** — reads `AGENTS.md` natively (recent versions; no `CLAUDE.md` is shipped, and adding one would suppress the native read). Subagents in `.claude/agents/`, skills in `.claude/skills/`, slash commands (`/cic-security-check`, `/cic-code-review`) in `.claude/commands/`. MCP in `.mcp.json`, tool allow-list in `.claude/settings.json`.
- **Codex** — reads `AGENTS.md` natively as its primary instruction file. MCP servers in `.codex/config.toml`. Codex uses the `## Code Review Rules` convention for review.
- **Other agents (e.g. Cursor)** — read `AGENTS.md` natively; that alone gives them the defaults and standards.

If an agent has no subagent/skill concept, it just applies the `standards/` directly.

## Tool configuration (MCP + Powers)

Tool strategy is documented agent-agnostically in [`standards/tool-use.md`](./standards/tool-use.md): a lean baseline catalog, a capability-driven tier added per project, and a **governed** process for proposing new servers (an agent may propose from official sources, but adding one is human-approved, least-privilege, read-only first, version-pinned — not free rein). Select tools by capability, not product name.

The MCP catalog is maintained once and mirrored into each agent's native file (`.kiro/settings/mcp.json`, `.mcp.json`, `.codex/config.toml`). Secrets are never committed — configs reference environment variables.

**GitHub note:** the `github` server is GitHub's official **remote** MCP server (`https://api.githubcopilot.com/mcp/`) and covers the GitHub **API** (issues, PRs, repos) — it authenticates at the host level (OAuth/PAT), so no token is committed. It is **not** the local `git` CLI; use the shell for local git operations.

## Deploying

Deployment follows the CIC "deploy from CloudShell via CodeBuild" pattern so operators need only the AWS CLI locally: `./deploy.sh` provisions a CodeBuild project in the target account and builds there; `./destroy.sh` tears down (keeping RETAINed user data unless `--purge-data`). Both are templates with `[INSERT]` points — wire them to the project's actual stacks and deploy steps. See the project's `docs/deploymentGuide.md`.

## Reviews

Three review procedures live in `standards/` — [`code-review.md`](./standards/code-review.md), [`security-review.md`](./standards/security-review.md), and [`doc-review.md`](./standards/doc-review.md) (run last). Trigger one by asking your agent for a review (e.g. "run a security review"); each agent has its own entry point (Kiro: `cic-code-reviewer` / `cic-security` / `cic-doc-reviewer` subagents; Claude: `/cic-code-review`, `/cic-security-check`, `/cic-doc-review`; Codex: follows the Verification section in `AGENTS.md`). They're read-only and independent, so they can run in parallel.

**Reports land in `.agents/reviews/`**, which is **gitignored** — reports are deliberately not committed (reviews run near handoff; committing them risks surfacing them to the customer). They won't show in `git status`, so check `.agents/reviews/` directly after a review and hand the reports to the repo owner manually.

## Starting a new project from this template

1. Clone the template; optionally strip history (see the root README's "Removing Commit History").
2. Fill in the defaults and project specifics — rename stacks, set the project slug in the scripts, update `AGENTS.md`'s project line.
3. Review `standards/` and keep what fits; the defaults assume AWS serverless + Next.js but adapt per project (documented exceptions as ADRs).
4. Build the application, then fill in the `docs/` templates for handoff.
