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

fail() {
  echo "$1" >&2
  return 1
}

ensure_repo_root() {
  [ -f "${SCRIPT_DIR}/config.yaml" ] || fail "Run this script from the coding-agent repository root."
}

timestamp() {
  date +"%Y%m%d-%H%M%S"
}

is_same_link() {
  local source="$1"
  local target="$2"

  [ -L "${target}" ] || return 1
  [ "$(readlink "${target}")" = "${source}" ]
}

backup_target() {
  local target="$1"
  local backup_root="$2"
  local base

  [ -e "${target}" ] || [ -L "${target}" ] || return 0

  mkdir -p "${backup_root}"
  base="$(basename "${target}")"
  mv "${target}" "${backup_root}/${base}"
  echo "Backed up ${target} -> ${backup_root}/${base}"
}

link_target() {
  local source="$1"
  local target="$2"
  local backup_root="$3"

  if is_same_link "${source}" "${target}"; then
    echo "Already linked: ${target} -> ${source}"
    return 0
  fi

  if [ -e "${target}" ] || [ -L "${target}" ]; then
    backup_target "${target}" "${backup_root}"
  fi

  ln -s "${source}" "${target}"
  echo "Linked ${target} -> ${source}"
}

ensure_directory_target() {
  local target="$1"
  local backup_root="$2"

  if [ -L "${target}" ]; then
    backup_target "${target}" "${backup_root}"
  elif [ -e "${target}" ] && [ ! -d "${target}" ]; then
    backup_target "${target}" "${backup_root}"
  fi

  mkdir -p "${target}"
}

link_directory_entries() {
  local source_dir="$1"
  local target_dir="$2"
  local backup_root="$3"
  local source
  local base

  ensure_directory_target "${target_dir}" "${backup_root}"

  for source in "${source_dir}"/*; do
    [ -e "${source}" ] || continue
    base="$(basename "${source}")"
    link_target "${source}" "${target_dir}/${base}" "${backup_root}"
  done
}

main() {
  ensure_repo_root || return 1

  local continue_dir="${HOME}/.continue"
  local repo_continue_dir="${SCRIPT_DIR}/.continue"
  local backup_root="${continue_dir}/backups/$(timestamp)"

  mkdir -p "${continue_dir}"

  link_target "${SCRIPT_DIR}/config.yaml" "${continue_dir}/config.yaml" "${backup_root}"
  link_target "${repo_continue_dir}/rules" "${continue_dir}/rules" "${backup_root}"
  link_target "${repo_continue_dir}/prompts" "${continue_dir}/prompts" "${backup_root}"
  link_directory_entries "${repo_continue_dir}/mcpServers" "${continue_dir}/mcpServers" "${backup_root}"
  link_target "${repo_continue_dir}/skills" "${continue_dir}/skills" "${backup_root}"

  cat <<'EOF'

Global Continue activation complete.

Continue will now use this coding-agent package by default in any project:
  - ~/.continue/config.yaml
  - ~/.continue/rules
  - ~/.continue/prompts
  - ~/.continue/mcpServers/*.yaml
  - ~/.continue/skills

Default tracked MCP servers are local:
  - File System
  - Playwright

Tavily can be enabled as an additional research-only MCP without changing the
repo tree:
  ./enable-tavily-mcp.sh

Next steps:
  1. Reload the VS Code window.
  2. Open Continue in any project.
  3. Confirm your rules, MCP servers, prompts, and skills are visible.
EOF
}

main "$@" || return $? 2>/dev/null || exit $?
