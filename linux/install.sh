#!/usr/bin/env bash
set -euo pipefail

# set -euo pipefail makes the script safer.
# -e stops on the first error
# -u treats unset variables as errors
# -o pipefail makes a pipeline fail if any part of it fails

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
# $0 invokes the current script name or path
# dirname extracts the directory portion of the path

# printf 'REPO_DIR: %s\n'  "$REPO_DIR"

# makes REPO_DIR available for child processes
export REPO_DIR

for step in "$REPO_DIR"/install/*.sh; do
    echo ">>> Running $(basename "$step")"
    bash "$step"
done

echo "Done. Log in on a TTY and run: Hyprland"
