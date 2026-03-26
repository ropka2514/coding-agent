---
name: Security Rule
---

Never store plaintext credentials or API keys in code; use environment variables or secrets managers.

Treat this repository as local-first and privacy-sensitive.

Do not send proprietary code, firmware, SDR captures, RF recordings, schematics,
telemetry traces, credentials, or other sensitive drone-detection material to
external services unless the user has explicitly approved a safe, high-level use.

Prefer local models, local tools, and local storage whenever possible.

If a remote model or MCP service is used, restrict the request to public,
non-sensitive, high-level research content and keep repository code and
internal data out of the prompt.

Flag hardcoded secrets, insecure defaults, unsafe shell commands, and
unnecessary data-exfiltration risks before proposing changes.
