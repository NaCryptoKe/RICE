#!/usr/bin/env bash
clear

# COLORS
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RESET='\033[0m'

export RED
export GREEN
export YELLOW
export BLUE
export RESET

set -Eeuo pipefail
# -E		errtrace
# -e		errexit
# -u		nounset
# -o pipefail	makes pipelines fail if any command fails

on_err() {
	local status=$?
	printf '%b[ERROR]%b Line %s: command "%s" failed with status %s\n' \
		"$RED" "$RESET" "${BASH_LINENO[0]}" "$BASH_COMMAND" "$status" >&2
}

on_exit() {
	local status=$?
	if (( status == 0 )); then
		printf '%b[EXIT]%b Script finished with status %s\n' \
			"$GREEN" "$RESET" "$status" >&2
	else
		printf '%b[EXIT]%b Script finished with status %s\n' \
			"$RED" "$RESET" "$status" >&2
	fi

	if [[ -n "${SUDO_KEEPALIVE_PID:-}" ]]; then
		kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true
	fi
}

trap on_err ERR
trap on_exit EXIT

keep_sudo_alive() {
	while sleep 60; do
		sudo -n -v || exit
	done
}

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
LOG_DIR="$STATE_DIR/rice/logs"

mkdir -p "$LOG_DIR"

LOG_FILE="$LOG_DIR/install-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1

if [[ -z "${PROJECT_DIR:-}" ]]; then
    printf '%b[Error]%b PROJECT_DIR is empty\n' "$RED" "$RESET" >&2
    exit 1
fi
printf "%bPROJECT DIRECTORY: %b%s\n" "$GREEN" "$RESET" "$PROJECT_DIR"
export PROJECT_DIR

# PREFLIGHT GATES
#
# Check if it launched using sudo
if (( EUID == 0 )); then
	printf "%b[ERROR]%b Run this script as a regular user, not root.\n" "$RED" "$RESET" >&2
	exit 1
fi

printf "%b ==== RUNNING AS A REGULAR USER ==== %b\n" "$BLUE" "$RESET"

# Check the OS
# Only run on arch machines
if ! (
	[[ -r /etc/os-release ]] &&
	source /etc/os-release &&
	[[ "${ID:-}" == "arch" ]]
); then
	printf '%b[ERROR]%b This installer requires Arch Linux.\n' \
		"$RED" "$RESET" >&2
	exit 1
fi

printf '%b ==== ARCH LINUX DETECTED ==== %b\n' "$BLUE" "$RESET"

# Checking if all required commands are available
required_commands=(pacman sudo curl git ping getent)
missing_commands=()

for cmd in "${required_commands[@]}"; do
	if ! command -v "$cmd" >/dev/null 2>&1; then
		missing_commands+=("$cmd")
	fi
done

if ((${#missing_commands[@]} > 0)); then
	printf '%b[ERROR]%b Missing required commands: %s\n' \
		"$RED" "$RESET" "${missing_commands[*]}" >&2
	exit 1
fi

printf '%b ==== REQUIRED COMMANDS FOUND === %b\n' "$BLUE" "$RESET"

# Check if IP ping, DNS and HTTPS work.
# Basically check internet availability.
if ! ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1; then
	printf '%b[ERROR]%b IP connectivity check failed.\n' "$RED" "$RESET" >&2
	exit 1
fi

if ! getent hosts archlinux.org >/dev/null 2>&1; then
	printf '%b[ERROR]%b DNS lookup failed.\n' "$RED" "$RESET" >&2
	exit 1
fi

if ! curl --fail --silent --show-error --location \
	--connect-timeout 5 --max-time 10 \
	https://archlinux.org/ -o /dev/null; then
	printf '%b[ERROR]%b HTTPS check failed.\n' "$RED" "$RESET" >&2
	exit 1
fi

printf '%b ==== NETWORK CHECKS PASSED ==== %b\n' "$BLUE" "$RESET"

# Check if another instance of pacman is running
PACMAN_LOCK="/var/lib/pacman/db.lck"

if [[ -e "$PACMAN_LOCK" ]]; then
	printf '%b[ERROR]%b Pacman lock exists: %s\n' \
		"$RED" "$RESET" "$PACMAN_LOCK" >&2
	printf '%b[WARNING]%b Another package operation may be running. Check before continuing.\n' "$YELLOW" "$RESET">&2
	exit 1
fi

printf '%b ==== PACMAN LOCK CHECK PASSED ==== %b\n' "$BLUE" "$RESET"

if ! sudo -v; then
	printf '%b[ERROR]%b Could not authenticate with sudo.\n' \
		"$RED" "$RESET" >&2
	exit 1
fi

keep_sudo_alive &
SUDO_KEEPALIVE_PID=$!

printf '%b ==== SUDO ACCESS CONFIRMED ==== %b\n' "$BLUE" "$RESET"

exit 0
