#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./start-ollama.sh [--foreground|--background]

Starts the local Ollama server used by Continue.

Defaults to foreground mode so the server stops when you close the terminal or
press Ctrl+C. Use --background if you want it detached for the current work
session.
EOF
}

mode="foreground"

case "${1:-}" in
  "")
    ;;
  --foreground)
    mode="foreground"
    ;;
  --background)
    mode="background"
    ;;
  -h|--help)
    usage
    exit 0
    ;;
  *)
    echo "Unknown argument: ${1}" >&2
    usage >&2
    exit 1
    ;;
esac

if pgrep -f '^ollama serve$' >/dev/null 2>&1; then
  echo "Ollama is already running."
  exit 0
fi

export OLLAMA_NO_CLOUD=1
export OLLAMA_CONTEXT_LENGTH=32768

if [ "${mode}" = "background" ]; then
  nohup ollama serve >/tmp/ollama-serve.log 2>&1 </dev/null &
  disown || true
  echo "Started Ollama in the background. Log: /tmp/ollama-serve.log"
  exit 0
fi

echo "Starting Ollama in the foreground. Stop it with Ctrl+C."
exec ollama serve
