#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SOURCE_FILE="${SCRIPT_DIR}/.continue/optional-mcp/tavily.yaml"
TARGET_DIR="${HOME}/.continue/mcpServers"
TARGET_FILE="${TARGET_DIR}/tavily.yaml"

mkdir -p "${TARGET_DIR}"
ln -sfn "${SOURCE_FILE}" "${TARGET_FILE}"

cat <<'EOF'
Enabled Tavily MCP.

This is a remote research-only integration and may send query content to Tavily.
Do not use it with proprietary code, local file contents, stack traces,
credentials, telemetry, or other sensitive project data.

Configured intent:
  - use Tavily for public-web research
  - keep local code and NDA material local
  - let the local model apply public findings back to the codebase

Reload VS Code or reload the Continue window to reconnect MCP servers.
EOF
