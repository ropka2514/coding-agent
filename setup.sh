#!/usr/bin/env bash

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

fail() {
  echo "$1" >&2
  return 1
}

SETUP_MODE="safe-web-research"

parse_args() {
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --safe-web-research)
        SETUP_MODE="safe-web-research"
        ;;
      --local-only)
        SETUP_MODE="local-only"
        ;;
      *)
        fail "Unknown option: $1"
        return 1
        ;;
    esac
    shift
  done
}

ensure_repo_root() {
  [ -f "${SCRIPT_DIR}/config.yaml" ] || fail "Run this script from the coding-agent repository root."
}

ensure_brew() {
  if command -v brew >/dev/null 2>&1; then
    return 0
  fi

  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
}

ensure_brew_path() {
  if command -v brew >/dev/null 2>&1; then
    return 0
  fi

  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

install_prereqs() {
  brew list node >/dev/null 2>&1 || brew install node
  brew list ollama >/dev/null 2>&1 || brew install ollama
  hash -r 2>/dev/null || true
  npm list -g skills >/dev/null 2>&1 || npm install -g skills
  npm list -g @modelcontextprotocol/server-filesystem >/dev/null 2>&1 || npm install -g @modelcontextprotocol/server-filesystem
  npm list -g @playwright/mcp >/dev/null 2>&1 || npm install -g @playwright/mcp
  npm list -g mcp-remote >/dev/null 2>&1 || npm install -g mcp-remote
}

export_ollama_runtime_env() {
  export OLLAMA_NO_CLOUD=1
  export OLLAMA_CONTEXT_LENGTH=32768
}

ollama_server_running() {
  pgrep -f '^ollama serve$' >/dev/null 2>&1
}

SETUP_STARTED_OLLAMA=0
SETUP_OLLAMA_PID=""

start_temporary_ollama() {
  if ollama_server_running; then
    echo "Ollama is already running."
    return 0
  fi

  export_ollama_runtime_env
  nohup ollama serve >/tmp/ollama-serve.log 2>&1 &
  SETUP_STARTED_OLLAMA=1
  SETUP_OLLAMA_PID="$!"
  echo "Started temporary Ollama server for setup. Log: /tmp/ollama-serve.log"
}

stop_temporary_ollama() {
  if [ "${SETUP_STARTED_OLLAMA}" -ne 1 ] || [ -z "${SETUP_OLLAMA_PID}" ]; then
    return 0
  fi

  kill "${SETUP_OLLAMA_PID}" >/dev/null 2>&1 || true
  wait "${SETUP_OLLAMA_PID}" 2>/dev/null || true
  SETUP_STARTED_OLLAMA=0
  SETUP_OLLAMA_PID=""
  echo "Stopped temporary Ollama server."
}

wait_for_ollama() {
  i=0
  until ollama list >/dev/null 2>&1; do
    i=$((i + 1))
    if [ "${i}" -ge 30 ]; then
      fail "Ollama did not become ready in time."
      return 1
    fi
    sleep 1
  done
}

pull_models() {
  ollama pull qwen2.5:14b
  ollama pull qwen2.5-coder:1.5b
  ollama pull nate/instinct
  ollama pull nomic-embed-text
}

link_continue_config() {
  CONTINUE_DIR="${HOME}/.continue"
  CONTINUE_CONFIG="${CONTINUE_DIR}/config.yaml"

  mkdir -p "${CONTINUE_DIR}"
  ln -sfn "${SCRIPT_DIR}/config.yaml" "${CONTINUE_CONFIG}"
  echo "Linked ${CONTINUE_CONFIG} -> ${SCRIPT_DIR}/config.yaml"
}

activate_global_continue() {
  "${SCRIPT_DIR}/activate-global-continue.sh"
}

apply_vscode_continue_settings() {
  "${SCRIPT_DIR}/apply-vscode-continue-settings.sh"
}

enable_tavily_research() {
  "${SCRIPT_DIR}/enable-tavily-mcp.sh"
}

main() {
  parse_args "$@" || return 1
  ensure_repo_root || return 1
  ensure_brew || return 1
  ensure_brew_path || return 1
  install_prereqs || return 1
  apply_vscode_continue_settings || return 1
  link_continue_config || return 1
  activate_global_continue || return 1
  start_temporary_ollama || return 1
  if ! wait_for_ollama; then
    stop_temporary_ollama
    return 1
  fi
  if ! pull_models; then
    stop_temporary_ollama
    return 1
  fi
  stop_temporary_ollama || return 1

  if [ "${SETUP_MODE}" = "safe-web-research" ]; then
    enable_tavily_research || return 1
  else
    "${SCRIPT_DIR}/disable-tavily-mcp.sh" >/dev/null 2>&1 || true
  fi

  cat <<'EOF'

Setup complete.

On a new machine, clone the repository, cd into coding-agent, and run:
  ./setup.sh

Continue should load ~/.continue/config.yaml, which is symlinked back to this
repository's config.yaml. Global rules, prompts, MCP servers, and skills are
also linked from this repository into ~/.continue/.

Default setup mode is safe web research:
  - local Ollama models
  - local filesystem MCP
  - local Playwright MCP
  - Tavily enabled for public-web research only
  - Continue telemetry disabled in VS Code settings
  - no remote coding model enabled by default

To keep Tavily off entirely:
  ./setup.sh --local-only

To re-enable research-safe Tavily later:
  ./enable-safe-web-research.sh

For day-to-day use, start Ollama only when you need local models:
  ./start-ollama.sh

If you start it in the background, stop it when you are done:
  ./stop-ollama.sh
EOF
}

main "$@" || return $? 2>/dev/null || exit $?
