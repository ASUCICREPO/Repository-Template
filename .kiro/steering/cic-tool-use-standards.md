---
inclusion: always
---

# Tool Use (Kiro)

Kiro-specific tool notes. The agent-agnostic tool-use principles are in the root `AGENTS.md`; the full capability map, server catalog, and tiers are in `standards/tool-use.md`. This file only covers what's specific to Kiro (Powers).

## Principles (see `AGENTS.md` and `standards/tool-use.md`)

- Use your tools to pull current documentation **before** building — tools are for design, not just debugging.
- Verify services, versions, and limits against live docs; don't rely on training data.
- Select tools by **capability**, not product name, so the same intent resolves on any agent.

## Powers are a Kiro-only layer on top of MCP

The MCP catalog (`standards/tool-use.md`, emitted into `.kiro/settings/mcp.json`) is the single source of truth for tools. **Kiro Powers** are an optional convenience that package some of those same MCP servers with bundled steering and keyword activation.

- For a capability that has a Power (e.g. IaC, observability, AWS docs), you may use the Power on Kiro **or** the plain MCP server — but **not both**, or Kiro exposes the capability twice and wastes context. Pick one host per capability.
- Baseline MCP servers that have no Power (GitHub, Context7, AWS Knowledge) live only in `.kiro/settings/mcp.json`.
- Never make a Power the *only* way to reach a baseline capability — other agents can't use Powers.
- `kiroPowers list` shows installed Powers; the Powers panel installs them.

## GitHub tooling

The GitHub MCP server covers the GitHub **API** (issues, PRs, repos) — it is not the local `git` CLI. Use the GitHub MCP tools for remote/API operations and the shell for local `git` commands.
