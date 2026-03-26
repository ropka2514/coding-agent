#!/usr/bin/env bash

set -euo pipefail

server_pids="$(pgrep -f '^ollama serve$' || true)"

if [ -z "${server_pids}" ]; then
  echo "Ollama is not running."
  exit 0
fi

echo "${server_pids}" | xargs kill
sleep 1

if pgrep -f '^ollama serve$' >/dev/null 2>&1; then
  echo "Requested Ollama shutdown, but the server is still running." >&2
  exit 1
fi

echo "Stopped Ollama."
