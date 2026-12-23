# Kiro Setup

Kiro configuration for ASU CIC projects: steering pointers, subagents, MCP servers, and (optionally) Powers. The shared, agent-agnostic guidance lives in the root `AGENTS.md` and `standards/`; this tree holds only Kiro-specific pieces.

## Prerequisites

- **uv / uvx** — runs the local MCP servers (`fetch`, `aws-diagram`) without manual installation. Install: https://docs.astral.sh/uv/getting-started/installation/
- The baseline GitHub, Context7, and AWS Knowledge servers are remote HTTP endpoints — no local runtime needed.
- **AWS credentials** — configure via the AWS CLI or environment variables when a project uses AWS-credentialed MCP servers or Powers.

## How tools are organized

Tool strategy is documented once, agent-agnostically, in `standards/tool-use.md` (capability map, baseline vs capability-driven tiers, and the governed process for proposing new servers). Read that first.

- **MCP catalog** is the single source of truth, emitted into `.kiro/settings/mcp.json` (here), `.mcp.json` (Claude), and `.codex/config.toml` (Codex).
- **Powers** are an optional Kiro-only convenience layered on the same MCP servers. For a capability that has both a Power and an MCP server, use one host per capability — don't install the Power *and* list its server, or Kiro exposes duplicate tools.

## MCP configuration

Baseline servers in `.kiro/settings/mcp.json`: `github` (remote), `context7`, `aws-knowledge`, plus optional `fetch` and `aws-diagram`. Add capability-driven servers per project following the governed-discovery steps in `standards/tool-use.md`.

- **GitHub** authenticates at the host level (OAuth on first use, or a PAT via your own secret mechanism) — no token committed to the repo.
- **Auto-approve read-only tools only.** Never auto-approve tools that modify resources.
- **Disable a server** with `"disabled": true`.
- **Personal tools/credentials** go in `~/.kiro/settings/mcp.json` (not committed).

## Powers (optional)

Install from the Powers panel (`kiroPowers configure` or the command palette). Consider them for capabilities where the Power's packaging adds value on Kiro (keyword activation, bundled context) — e.g. `aws-infrastructure-as-code`, `aws-observability`, `figma`. Non-Kiro agents use the equivalent MCP servers instead.

## Resources

- Kiro MCP docs: https://kiro.dev/docs/mcp
- Kiro Powers docs: https://kiro.dev/docs/powers
- AWS MCP servers catalog: https://github.com/awslabs/mcp
