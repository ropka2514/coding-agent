#!/usr/bin/env bash

set -euo pipefail

SOURCE_PATH="$0"
if [ -n "${BASH_SOURCE:-}" ]; then
  SOURCE_PATH="${BASH_SOURCE[0]}"
fi

SCRIPT_DIR="${PWD}"
if [ ! -f "${SCRIPT_DIR}/config.yaml" ] && [ -n "${SOURCE_PATH}" ]; then
  case "${SOURCE_PATH}" in
    */*)
      SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "${SOURCE_PATH}")" && pwd)"
      ;;
  esac
fi

if [ ! -f "${SCRIPT_DIR}/config.yaml" ]; then
  echo "Run this script from the coding-agent repository root." >&2
  exit 1
fi

"${SCRIPT_DIR}/apply-vscode-continue-settings.sh"
"${SCRIPT_DIR}/activate-global-continue.sh"
"${SCRIPT_DIR}/enable-tavily-mcp.sh"
"${SCRIPT_DIR}/audit-safe-web-research.sh"

cat <<'EOF'

Safe web research mode is active.

Operational boundary:
  - local code analysis and edits stay on local models and local MCP tools
  - Tavily is available only for public-web research
  - remote coding models remain disabled in config.yaml
  - Continue telemetry is disabled

Important caveat:
  - this reduces leakage risk but cannot guarantee safety if you manually paste
    code or proprietary details into a remote query, or if you choose an online
    assistant in the Continue UI

Recommended usage:
  - ask generic research questions
  - avoid local code, stack traces, file paths, proprietary names, and secrets
  - let the local model apply public findings back to your codebase
EOF
