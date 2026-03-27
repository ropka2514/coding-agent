# Data Safe Coding Agent

This repository packages a portable, local-first Continue setup for
hardware-level drone-detection development.

Default rule: keep source code, firmware, SDR captures, RF data, schematics,
telemetry traces, credentials, and other sensitive project material local.

## Models

- `Data Safe Coding Agent` -> `qwen2.5:14b`
- `qwen-autocomplete` -> `qwen2.5-coder:1.5b`
- `instinct-next-edit` -> `nate/instinct`
- `local-embeddings` -> `nomic-embed-text`
- Optional remote research model: `claude-sonnet-4-20250514`

The Anthropic model is disabled by default and should only be used for
high-level public research. Do not send code or sensitive project data to it.

The primary local chat model is configured with a `32768` token context window
to avoid premature context-limit failures during agent-mode workspace analysis.

## Rules, Prompt, and MCP

- Rules live in `.continue/rules/`
- The `Refactor Module` prompt is stored in `.continue/prompts/` and registered
  inline in `config.yaml`
- MCP server definitions live in `.continue/mcpServers/`

Configured default MCP servers:

- File System MCP
- Playwright MCP

Optional remote MCP:

- Tavily Research Only MCP

Tavily is a remote service. When enabled, it is for sanitized public-web
research only. Do not send code or sensitive internal data through it.

## Skills

Skills are vendored into `.continue/skills/` for portability.

Installed core sets:

- `obra/superpowers`:
  `brainstorming`, `dispatching-parallel-agents`, `executing-plans`,
  `finishing-a-development-branch`, `receiving-code-review`,
  `requesting-code-review`, `subagent-driven-development`,
  `systematic-debugging`, `test-driven-development`,
  `using-git-worktrees`, `using-superpowers`,
  `verification-before-completion`, `writing-plans`, `writing-skills`
- `anthropics/skills`:
  `pdf`, `docx`, `pptx`, `xlsx`, `frontend-design`
- `vercel-labs/agent-browser`:
  `agent-browser`
- `obra/episodic-memory`:
  `remembering-conversations`
- `remotion-dev/skills`:
  `remotion-best-practices`
- `openclaw/openclaw`:
  vendored full bundle, including `github`, `gh-issues`, `himalaya`,
  `notion`, `obsidian`, `session-logs`, `slack`, `tmux`, `trello`,
  `weather`, `1password`, and many others

## Setup

From the repository root:

```bash
./setup.sh
```

`setup.sh` installs Homebrew if needed, installs `node` and `ollama`, installs
the `skills` CLI, installs the local MCP runtimes, pulls the required models,
applies VS Code Continue privacy defaults, links the global Continue config,
rules, prompts, and skills to this repository, links the default local MCP
files, and enables Tavily in research-only mode.

If you want a strict local-only setup with no remote search MCP, use:

```bash
./setup.sh --local-only
```

If Ollama is not already running, `setup.sh` starts it temporarily to download
models and shuts it back down before exiting. It is intended for first-time
machine setup, not for day-to-day use.

No `data:` telemetry destinations are configured in `config.yaml`.
`setup.sh` also disables Continue telemetry in VS Code user settings.

After vendoring or changing skills, restart Continue or reload the VS Code
window so the extension picks up the updated `.continue/skills/` tree.

## Make It Global

To make this decked-out Continue setup the default in every project on this
machine, run:

```bash
./activate-global-continue.sh
```

That script links these global Continue paths back to this repository:

- `~/.continue/config.yaml`
- `~/.continue/rules`
- `~/.continue/prompts`
- `~/.continue/skills`

For MCP servers, it creates a real `~/.continue/mcpServers/` directory and
links the default tracked MCP YAML files into it. That lets you enable or
disable optional remote MCPs like Tavily per machine without mutating the repo
tree.

`setup.sh` also runs this activation step automatically.

## Optional Remote Search

The default `./setup.sh` path enables Tavily in research-only mode. If you
want to re-apply that posture later:

```bash
./enable-safe-web-research.sh
```

If you only need to toggle Tavily itself:

```bash
./enable-tavily-mcp.sh
```

Disable Tavily again:

```bash
./disable-tavily-mcp.sh
```

Audit the research-safe posture:

```bash
./audit-safe-web-research.sh
```

When Tavily is enabled, queries can be sent to Tavily's remote MCP service. The
intended pattern is:

- the local agent rewrites the need into a sanitized public-web question
- Tavily sees only the sanitized research query
- the local model then applies the public findings back to your code locally

Recommended workflow when Tavily is enabled:

1. Use Tavily for public research only.
2. Ask generic, sanitized questions that do not contain code or NDA material.
3. Let the local model map those public findings back onto the codebase locally.

This repository includes a global `Remote Research Boundary` rule and a `Safe Web
Research` prompt to reinforce that workflow.

## Daily Use

The VS Code Continue extension will automatically use this global config once
the symlinks are in place. The only regular runtime dependency is the local
Ollama server.

Start it when you need local models:

```bash
./start-ollama.sh
```

That runs Ollama in the foreground so it stops when you close the terminal or
press `Ctrl+C`.

If you want it detached for the current work session:

```bash
./start-ollama.sh --background
```

When you are done with a background session:

```bash
./stop-ollama.sh
```

## VS Code

Recommended extensions:

- Continue
- YAML by Red Hat

Suggested flow:

1. Open `coding-agent` in VS Code.
2. Run `./setup.sh` once on a new machine.
3. Open any project in VS Code.
4. Start Ollama only when you want local model features.
5. Open the Continue sidebar and confirm it is using `~/.continue/config.yaml`.
6. Use Agent mode when you want MCP tools available.

## Usage Notes

- You do not need a daily VS Code bootstrap step after the initial setup.
- `./setup.sh` defaults to a research-safe profile, not strict local-only.
- Use `./setup.sh --local-only` if you do not want any remote search MCP.
- If you sign in to Continue, the UI may still offer online assistants. For
  strict local-only use, stay signed out and select only `Data Safe Coding Agent`.
- Keep the Anthropic model commented out unless you explicitly need it.
- Keep proprietary drone-detection material local.
- Tavily can improve research, but no script can guarantee future prompts stay
  sanitized if you manually include proprietary details in them.
- `permissions.yaml` is intentionally not committed; Continue can create it automatically.
