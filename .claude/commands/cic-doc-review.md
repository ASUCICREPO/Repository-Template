---
description: Review documentation accuracy and handoff readiness against CIC standards.
---

The user has triggered a documentation review. Follow the canonical procedure in `standards/doc-review.md` (repo root): reconcile the docs against the codebase, run the handoff-readiness checklist (required core docs and scripts present, no leftover `[INSERT_*]` or source-project names, `GETTING_STARTED.md` removed; roadmap optional), and separate auto-checkable findings from "confirm with human" items. Write a Markdown report to `.agents/reviews/doc-review-YYYY-MM-DD.md` (untracked), then point the user to it and invite them to resolve the confirm items interactively. Best run after the code and security reviews.
