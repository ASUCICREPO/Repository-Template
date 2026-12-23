# Architecture Diagram Standards (opt-in)

Conventions for architecture diagrams in design docs. (Lambda function-boundary guidance lives in [`backend.md`](./backend.md).)

## Format: draw.io XML (not Mermaid)

Author architecture diagrams as draw.io XML in a fenced ```drawio code block. draw.io files open and edit visually in VS Code, diagrams.net, or any compatible editor; support AWS icons natively; and export to PNG/SVG/PDF. Avoid Mermaid for architecture diagrams.

### Template

````markdown
## Architecture

```drawio
<mxGraphModel dx="1186" dy="794" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1100" pageHeight="850" math="0" shadow="0">
  <root>
    <mxCell id="0" />
    <mxCell id="1" parent="0" />
    <!-- Architecture cells here -->
  </root>
</mxGraphModel>
```
````

### Conventions

- Use current AWS icon shapes when available.
- Group related services in containers/swimlanes (Frontend, API Layer, Compute, Storage, Auth, and others as the project needs).
- Label every connection with its protocol or action ("HTTPS", "REST", "Retrieve", etc.).
- Show security boundaries: encryption at rest, TLS in transit, IAM role assignments.
- Consistent colors per layer; top-to-bottom layout (users at top, storage at bottom); landscape ~1100×850 for readability.

### Generating a PNG

After writing the draw.io XML, generate a PNG for the docs using whatever diagram tool your environment provides (e.g. an AWS diagram MCP server's generate-diagram tool, or export from a draw.io editor). Save it under the repo's diagram/media directory referenced by the docs.
