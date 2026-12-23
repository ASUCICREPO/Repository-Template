# Tool-Use Standards

> **Placeholder — finalized in Phase 3 (tooling pass).** Content pending the MCP/Powers strategy research (`.agents/tasks/mcp-tooling-strategy-research.md`). This file will hold the agent-agnostic tool-use guidance: how to discover and use the available tools (MCP servers across all agents; Kiro Powers where present), the tool catalog and what each capability maps to, and the "verify current docs before building" discipline.

Interim guidance (see [`../AGENTS.md`](../AGENTS.md) → Working principles):

- Use the tools your environment provides to pull current documentation and reference material **before** writing code — tools are for design, not just debugging.
- Verify services, versions, and limits against live docs rather than training data; prefer official sources (AWS knowledge/documentation tools, library-docs tools).
- Kiro users: Kiro Powers may provide richer equivalents of some MCP capabilities. Other agents use the MCP servers configured for the project.
