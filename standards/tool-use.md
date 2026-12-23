# Tool-Use Standards

How agents discover and use tools in this template. The MCP server catalog is the single source of truth; see [`../AGENTS.md`](../AGENTS.md) for the always-on principles (verify current docs before building; tools are for design, not just debugging).

Select tools by **capability, not product name**, so the same intent resolves on any agent. Kiro users may have a Kiro **Power** that packages the same capability; other agents use the MCP server. They expose the same underlying capability — use whichever your environment has, not both.

## Baseline catalog (configured by default)

A lean set every project starts with. These are emitted into each agent's native config (`.kiro/settings/mcp.json`, `.mcp.json`, `.codex/config.toml`).

| Capability | Server | Transport | Notes |
|---|---|---|---|
| GitHub API (issues, PRs, repos) | GitHub official remote server — `https://api.githubcopilot.com/mcp/` | http | Host-level OAuth/PAT; no local runtime. **Not** the local `git` CLI — use the shell for local git. |
| Library/framework docs | Context7 — `https://mcp.context7.com/mcp` | http | Up-to-date, version-specific library docs. |
| AWS docs / knowledge | AWS Knowledge (managed) — `https://knowledge-mcp.global.api.aws` | http | Latest AWS docs, API refs, What's New, Well-Architected. |

Optional baseline (enable if useful): **fetch** (`uvx mcp-server-fetch`) for web→markdown, and **aws-diagram** (`uvx awslabs.aws-diagram-mcp-server@latest`) for architecture diagrams. Many agents have a built-in web fetch that overlaps with `fetch`.

## Capability-driven tier (add per project)

Add only when the project needs the capability. All `awslabs.*` servers run via `uvx awslabs.<pkg>@latest`. **Verify the current package id and whether it is preview or GA against the [awslabs MCP catalog](https://github.com/awslabs/mcp) before adding** — the catalog changes frequently, and some standalone servers are being consolidated into a broader AWS API server.

| Capability | MCP server | Kiro Power equivalent |
|---|---|---|
| IaC / CDK guidance | `awslabs.aws-iac-mcp-server` | `aws-infrastructure-as-code` |
| Serverless (SAM lifecycle) | `awslabs.aws-serverless-mcp-server` | — |
| Pricing / cost estimates | `awslabs.aws-pricing-mcp-server` | — |
| Observability (metrics, logs) | `awslabs.cloudwatch-mcp-server` | `aws-observability` |
| Security audit (CloudTrail) | `awslabs.cloudtrail-mcp-server` | `aws-observability` |
| AWS docs (local server) | `awslabs.aws-documentation-mcp-server` | (bundled in `aws-observability`) |
| Design system | Figma MCP server | `figma` |

For a capability that exists both as a Power and an MCP server, pick **one host per capability on Kiro** — don't install the Power *and* list its server, or Kiro exposes duplicate tools and wastes context. Keep capability-tier servers out of the committed baseline so a Kiro user who prefers the Power isn't forced into a duplicate.

## Governed discovery (proposing new servers)

An agent may **propose** adding a tool when it identifies a genuine project need, but adding one is a human-approved step — never free rein. Treat every MCP server as untrusted code with exactly the access you grant it.

1. **Identify the capability** the project needs (not a specific product).
2. **Propose from a known/official source** — the awslabs catalog, the official server for a service, or a vetted registry. Don't pull arbitrary third-party servers.
3. **Get user approval** before adding it to any config. Surface what it does and why.
4. **Least privilege, read-only first** — scope credentials narrowly; prefer read-only tools; require human approval for anything that writes or is irreversible.
5. **Pin the version** and record the addition. Re-review if the server or its tool definitions change.

Keep the baseline lean; grow it deliberately.

## Per-agent configuration

One canonical catalog, three native files (same servers, different format — not a shared file):

- **Kiro** — `.kiro/settings/mcp.json` (JSON `mcpServers`; `disabled`, `autoApprove`). Secrets via the `env` map / `${VAR}`. Powers are configured separately (Powers panel), not here.
- **Claude Code** — `.mcp.json` (JSON `mcpServers`; `${VAR}` and `${VAR:-default}` expansion). Tool allow-listing in `.claude/settings.json` under `permissions.allow` as `mcp__<server>__<tool>`.
- **Codex** — `.codex/config.toml` (TOML `[mcp_servers.<id>]`). **No `${VAR}` expansion** — pass secrets by env-var *name*: `env_vars` (stdio) and `bearer_token_env_var` / `env_http_headers` (http). Writing `"${VAR}"` lands a literal string and fails.

Secrets are never committed — configs reference environment variables, and each user supplies their own (e.g. GitHub auth via the agent's OAuth/secret mechanism).

Sources for the governance guidance above (web, treated as untrusted input; rephrased for licensing compliance): [nhimg: allowlists vs dynamic discovery](https://nhimg.org/agent-tool-allowlisting-vs-dynamic-tool-discovery-guide), [nhimg: governing discovery](https://nhimg.org/faq/how-should-organisations-govern-mcp-server-discovery-in-developer-tools/), [codewithkarani: MCP least privilege](https://www.codewithkarani.com/blog/mcp-server-security-tool-poisoning-least-privilege).
