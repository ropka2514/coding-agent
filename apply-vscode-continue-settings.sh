#!/usr/bin/env bash

set -euo pipefail

SETTINGS_FILE="${HOME}/Library/Application Support/Code/User/settings.json"
SETTINGS_DIR="$(dirname "${SETTINGS_FILE}")"

mkdir -p "${SETTINGS_DIR}"

node - "${SETTINGS_FILE}" <<'NODE'
const fs = require('fs');
const path = process.argv[2];

let settings = {};
if (fs.existsSync(path)) {
  const raw = fs.readFileSync(path, 'utf8').trim();
  if (raw) {
    settings = JSON.parse(raw);
  }
}

settings["continue.telemetryEnabled"] = false;
delete settings["continue.remoteConfigServerUrl"];
delete settings["continue.userToken"];

fs.writeFileSync(path, JSON.stringify(settings, null, 4) + "\n");
NODE

cat <<'EOF'
Applied VS Code Continue privacy defaults.

- continue.telemetryEnabled = false
- continue.remoteConfigServerUrl removed
- continue.userToken removed

If you are signed in to Continue and want strict local-only behavior, sign out
and avoid selecting any online assistant or model in the Continue UI.
EOF
