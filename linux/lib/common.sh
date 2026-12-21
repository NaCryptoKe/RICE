#!/usr/bin/env bash
# Shared helpers sourced by install.sh and every install/NN-*.sh step.

[[ -n "${_RICE_COMMON_LOADED:-}" ]] && return 0
_RICE_COMMON_LOADED=1

set -Eeuo pipefail

: "${PROJECT_DIR:?install.sh must export PROJECT_DIR}"

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/rice"
BACKUP_DIR="${BACKUP_DIR:-$STATE_DIR/backups/$(date +%Y%m%d-%H%M%S)}"
export BACKUP_DIR

DRY_RUN="${DRY_RUN:-0}"

# Colors only when stdout is a TTY (keeps log files readable)
if [[ -t 1 ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    RESET='\033[0m'
else
    RED=''
    GREEN=''
    YELLOW=''
    BLUE=''
    RESET=''
fi 

# HH:MM:SS
_ts() { date +%H:%M:%S; }

info() { printf '%b[%s ::]%b %s\n' "$BLUE" "$(_ts)" "$RESET" "$*"; }
warn() { printf '%b[%s !!]%b %s\n' "$YELLOW" "$(_ts)" "$RESET" "$*" >&2; }
die()  { printf '%b[%s xx]%b %s\n' "$RED" "$(_ts)" "$RESET" "$*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

run() {
    if [[ "$DRY_RUN" == "1" ]]; then
        printf '%b[dry-run]%b' "$YELLOW" "$RESET"
        printf ' %q' "$@"
        printf '\n'
    else
        "$@"
    fi
}

on_err() {
    local status=$?
    local src="${BASH_SOURCE[1]:-${BASH_SOURCE[0]}}"
    local line="${BASH_LINENO[0]:-${LINENO}}"
    warn "Command failed (exit $status) at ${src}:${line} -> ${BASH_COMMAND}"
}

trap on_err ERR
