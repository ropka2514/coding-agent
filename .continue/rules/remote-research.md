---
name: Remote Research Boundary
---

Tavily and any other remote MCP service are for public-web research only.

Never send source code, diffs, file contents, stack traces, full file paths,
commit hashes, class names unique to this repository, secrets, credentials,
captured telemetry, RF signatures, SDR recordings, schematics, or any other
NDA-protected material to remote services.

When remote research is useful, first translate the problem into sanitized,
generic questions using only public concepts such as language names, framework
names, standards, protocols, error categories, and platform behavior.

Good remote query style:
- "C# HttpClient socket exhaustion best practice"
- "ASP.NET Core background service graceful shutdown pattern"
- "Qwen 2.5 Ollama context length behavior"

Bad remote query style:
- anything that includes local code
- anything that includes private filenames or proprietary identifiers
- anything that includes internal protocol details or customer data

Use remote search to gather public facts and examples. Apply the findings to
the local codebase locally.

If the best remote query would require internal details, do not send them.
Ask the user before proceeding.
