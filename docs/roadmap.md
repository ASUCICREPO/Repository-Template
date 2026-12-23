# [INSERT_PROJECT_NAME] — Roadmap

Features the CIC anticipates [INSERT_PROJECT_NAME] will want **after handoff**. These were out of scope for the initial engagement; this roadmap captures them — with enough design detail to start — so the customer can hit the ground running.

> **These are suggestions, not commitments.** Each item reflects the team's understanding at handoff of where the product is likely to go. Priorities, effort estimates, and approaches are starting points to validate, not a delivery plan.

**Roadmap vs. Modification Guide:** this document is the *what to build next* — anticipated features and how to approach them. For the *how to change what already exists* (adding an endpoint, swapping a model, editing a page), see the [Modification Guide](./modificationGuide.md).

## Anticipated Features

| Feature | Value | Rough Effort | Status | Details |
|---------|-------|-------------|--------|---------|
| [INSERT_FEATURE_NAME] | [INSERT one-line user/business value] | [S / M / L] | Not started | [INSERT_FEATURE](./roadmap/INSERT-feature.md) |

> Effort is a rough t-shirt size (S/M/L), not an estimate. "Status" tracks whether the customer has picked it up after handoff.

## How to use this roadmap

1. Each row links to a detail file in [`roadmap/`](./roadmap/) with the problem, a proposed approach, the components it touches, and an implementation sketch.
2. Validate the approach against the current codebase before starting — see the [Modification Guide](./modificationGuide.md) for the mechanics and `standards/` for the engineering patterns.
3. For anything involving a new AWS service, verify current capabilities and pricing against live docs rather than assuming what the detail file describes is still current.

> **[PLACEHOLDER]** Add one row per anticipated feature and a matching detail file in `roadmap/`. If the project has only a single small anticipated feature, a filled-in row here may be enough — a detail file is most useful when the feature is substantial or spans multiple components. Remove this document if there are no anticipated post-handoff features.
