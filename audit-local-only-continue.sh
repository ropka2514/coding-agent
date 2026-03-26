#!/usr/bin/env bash

set -euo pipefail

CONTINUE_DIR="${HOME}/.continue"
SETTINGS_FILE="${HOME}/Library/Application Support/Code/User/settings.json"
CONFIG_FILE="${CONTINUE_DIR}/config.yaml"
EXIT_CODE=0

pass() {
  echo "PASS: $1"
}

warn() {
  echo "WARN: $1"
  EXIT_CODE=1
}

if [ -L "${CONFIG_FILE}" ]; then
  pass "~/.continue/config.yaml is linked to a managed config"
else
  warn "~/.continue/config.yaml is not a symlink"
fi

if rg -n '^[[:space:]]*provider:[[:space:]]*anthropic' "${CONFIG_FILE}" >/dev/null 2>&1; then
  warn "An uncommented anthropic provider entry exists in config.yaml"
else
  pass "No active anthropic model is enabled in config.yaml"
fi

if [ -e "${CONTINUE_DIR}/mcpServers/tavily.yaml" ] || [ -L "${CONTINUE_DIR}/mcpServers/tavily.yaml" ]; then
  warn "Tavily MCP is enabled"
else
  pass "Tavily MCP is disabled"
fi

if [ -f "${SETTINGS_FILE}" ]; then
  node - "${SETTINGS_FILE}" <<'NODE'
const fs = require('fs');
const path = process.argv[2];
const settings = JSON.parse(fs.readFileSync(path, 'utf8'));
const telemetry = settings["continue.telemetryEnabled"];
const remoteUrl = settings["continue.remoteConfigServerUrl"];
const userToken = settings["continue.userToken"];

if (telemetry === false) {
  console.log("PASS: Continue telemetry is disabled in VS Code settings");
} else {
  console.log("WARN: Continue telemetry is not explicitly disabled in VS Code settings");
  process.exitCode = 1;
}

if (remoteUrl === undefined && userToken === undefined) {
  console.log("PASS: Continue remote config settings are not present");
} else {
  console.log("WARN: Continue remote config settings are present in VS Code settings");
  process.exitCode = 1;
}
NODE
  node_status=$?
  if [ "${node_status}" -ne 0 ]; then
    EXIT_CODE=1
  fi
else
  warn "VS Code settings.json was not found"
fi

cat <<'EOF'
NOTE: This audit does not verify Continue account sign-in state.
If you are signed in, Continue may still offer online assistants in the UI.
For strict local-only use, stay signed out and select only the local agent.
EOF

exit "${EXIT_CODE}"
