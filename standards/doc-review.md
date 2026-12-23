# Documentation Review Procedure

The agent-agnostic procedure for reviewing a repository made from this template for **documentation accuracy and handoff readiness**. It finds gaps/mismatches between the docs and the codebase, and verifies the template's handoff requirements are met. Any coding agent runs it however the review is requested.

Pair with [`code-review.md`](./code-review.md) and [`security-review.md`](./security-review.md). This review is most useful **last** — after code and security — since it checks the docs against the code those reviews just examined.

## Scope

- `docs/` and the root `README.md`
- Root scripts: `deploy.sh`, `destroy.sh`, `buildspec.yml`
- The codebase, as the source of truth the docs are checked against (API surface, endpoints, env vars, commands)

## Principle: auto-check the textual, flag the semantic

Some checks are high-confidence and automatable; others are judgment calls the agent should **report for human confirmation**, not assert as defects.

**Automatable (assert directly):**
- Required files present/absent (see checklist).
- Leftover `[INSERT_*]` placeholders anywhere in committed docs or scripts.
- Broken internal links/anchors.
- API endpoints/params in `docs/APIDoc.md` that no longer exist in code — and endpoints in code missing from the API doc.
- Env vars or commands named in docs that don't exist in `deploy.sh` / `destroy.sh` / `buildspec.yml`.
- Leftover project-specific names from source projects (e.g. `SPORTx`, `Propel`) or placeholder slugs (`[INSERT_PROJECT_SLUG]`, `[INSERT_STACK_NAME]`) in committed files.
- Presence of `GETTING_STARTED.md` (must be deleted before handoff).

**Flag for human confirmation (report as "confirm", don't assert):**
- Whether the described architecture still matches intent (architecture drift is semantic).
- Whether `costEstimate.md` assumptions/numbers still hold.
- Whether an omission is a real gap or an intentional, documented exception.

## Handoff-readiness checklist

### Required core docs (present and filled in)
- `README.md` (root — the handoff template, placeholders filled)
- `docs/costEstimate.md`
- `docs/deploymentGuide.md`
- `docs/userGuide.md`
- `docs/APIDoc.md`
- `docs/architectureDeepDive.md`
- `docs/modificationGuide.md`
- `docs/projectClosure.md`

A missing required doc is a finding **unless** the project documents it as an intentional exception.

### Optional
- `docs/roadmap.md` + `docs/roadmap/` — optional; absent is fine, no finding. If present, its detail-file links should resolve and the `EXAMPLE-feature.md` scaffold should be removed or replaced.

### Required scripts
- `deploy.sh`, `destroy.sh`, `buildspec.yml` present at root — unless documented as an exception.

### Must be removed before handoff
- `GETTING_STARTED.md` — internal CIC dev doc; flag its presence as a **blocking** handoff item.
- No leftover `[INSERT_*]` / placeholder slugs in committed docs or scripts.
- No source-project names left in template docs/scripts.

## Procedure

1. Run the file-presence and placeholder/name scans (automatable checks above).
2. Reconcile `docs/APIDoc.md` against the actual API surface in `backend/`; reconcile commands/env vars in docs against the scripts.
3. Validate internal doc links/anchors.
4. Compile the semantic "confirm" items (architecture, cost assumptions, suspected gaps) for the human.

## Report

Write a Markdown report to `.agents/reviews/doc-review-YYYY-MM-DD.md` (untracked by design).

Structure: summary with severity counts and a handoff-readiness verdict (ready / blocking items remain); then findings. Each finding carries ID (`DOC-001`, …), severity (**Critical / High / Medium / Low** — a leftover `GETTING_STARTED.md` or unfilled placeholder in a customer-facing doc is High/blocking), `file:line` where applicable, evidence, and a concrete fix. Keep the "confirm with human" items in their own clearly-labeled section so they aren't mistaken for asserted defects.

## Next steps (hand back to the reviewer)
End with a "Next steps" that states the report path (untracked, easy to miss) and invites the reviewer to ask about a specific finding ID — especially to resolve the "confirm with human" items — interactively.
