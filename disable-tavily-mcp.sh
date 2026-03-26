#!/usr/bin/env bash

set -euo pipefail

TARGET_FILE="${HOME}/.continue/mcpServers/tavily.yaml"

if [ -L "${TARGET_FILE}" ] || [ -e "${TARGET_FILE}" ]; then
  rm -f "${TARGET_FILE}"
  echo "Disabled Tavily MCP."
else
  echo "Tavily MCP was not enabled."
fi

echo "Reload VS Code or reload the Continue window to reconnect MCP servers."
