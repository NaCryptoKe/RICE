#!/usr/bin/env bash
clear

set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
export PROJECT_DIR

# Load shared helpers (colors, info/warn/die, run, step ERR trap)
# shellcheck source=lib/common.sh
source "$PROJECT_DIR/lib/common.sh"

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
LOG_DIR="$STATE_DIR/rice/logs"
mkdir -p "$LOG_DIR"

LOG_FILE="$LOG_DIR/install-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1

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

trap on_exit EXIT

keep_sudo_alive() {
	while sleep 60; do
		sudo -n -v || exit
	done
}

info "PROJECT DIRECTORY: $PROJECT_DIR"

# PREFLIGHT GATES
if (( EUID == 0 )); then
	die "Run this script as a regular user, not root."
fi
info "RUNNING AS A REGULAR USER"

if ! (
	[[ -r /etc/os-release ]] &&
	source /etc/os-release &&
	[[ "${ID:-}" == "arch" ]]
); then
	die "This installer requires Arch Linux."
fi
info "ARCH LINUX DETECTED"

required_commands=(pacman sudo curl git ping getent)
missing_commands=()
for cmd in "${required_commands[@]}"; do
	if ! have "$cmd"; then
		missing_commands+=("$cmd")
	fi
done
if (( ${#missing_commands[@]} > 0 )); then
	die "Missing required commands: ${missing_commands[*]}"
fi
info "REQUIRED COMMANDS FOUND"

if ! ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1; then
	die "IP connectivity check failed."
fi
if ! getent hosts archlinux.org >/dev/null 2>&1; then
	die "DNS lookup failed."
fi
if ! curl --fail --silent --show-error --location \
	--connect-timeout 5 --max-time 10 \
	https://archlinux.org/ -o /dev/null; then
	die "HTTPS check failed."
fi
info "NETWORK CHECKS PASSED"

PACMAN_LOCK="/var/lib/pacman/db.lck"
if [[ -e "$PACMAN_LOCK" ]]; then
	warn "Another package operation may be running. Check before continuing."
	die "Pacman lock exists: $PACMAN_LOCK"
fi
info "PACMAN LOCK CHECK PASSED"

if ! sudo -v; then
	die "Could not authenticate with sudo."
fi
keep_sudo_alive &
SUDO_KEEPALIVE_PID=$!
info "SUDO ACCESS CONFIRMED"

for step in "$PROJECT_DIR"/install/[0-9][0-9]-*.sh; do
	[[ -e "$step" ]] || continue
	info "Running $(basename "$step")"
	bash "$step"
done

exit 0
