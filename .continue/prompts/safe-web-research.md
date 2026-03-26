---
name: Safe Web Research
description: Research public-web information without sending local code or NDA material.
invokable: true
---

Use Tavily only for public-web research.

Rewrite the question into sanitized search queries that avoid code, stack
traces, file paths, proprietary names, credentials, telemetry, or other
sensitive material.

Gather public information, summarize it locally, and then apply the findings to
the local codebase without sending repository content to remote services.

If a useful answer would require revealing internal details, stop and ask for
approval first.
