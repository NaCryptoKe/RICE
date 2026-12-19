
#!/usr/bin/env bash
set -Eeuo pipefail

printf "\n==== Installing JINX boot splash ====\n"

# Validate repository location.
if [[ -z "${REPO_DIR:-}" ]]; then
    echo "ERROR: REPO_DIR is not set." >&2
    exit 1
fi

SPLASH_SOURCE="$REPO_DIR/linux/assets/boot-splash/jinx-splash.bmp"
SPLASH_DEST="/etc/boot-splash/jinx-splash.bmp"
PRESET="/etc/mkinitcpio.d/linux.preset"
PRESET_BACKUP="/etc/mkinitcpio.d/linux.preset.rice-backup"
BACKUP_DIR="/var/lib/rice/boot-splash"

# Check required files and tools.
for cmd in sudo file mkinitcpio objdump; do
    command -v "$cmd" >/dev/null || {
        echo "ERROR: Required command not found: $cmd" >&2
        exit 1
    }
done

if [[ ! -f "$SPLASH_SOURCE" || ! -f "$PRESET" ]]; then
    echo "ERROR: Splash image or mkinitcpio preset is missing." >&2
    exit 1
fi

# Verify image dimensions.
IMAGE_INFO="$(file "$SPLASH_SOURCE")"

if [[ "$IMAGE_INFO" != *"566 x 167"* ]]; then
    echo "ERROR: Expected a 566x167 splash image." >&2
    exit 1
fi

# Find the UKI configured by mkinitcpio.
UKI="$(sed -n 's/^default_uki="\([^"]*\)".*/\1/p' "$PRESET")"

if [[ -z "$UKI" || ! -f "$UKI" ]]; then
    echo "ERROR: Could not find the configured UKI." >&2
    exit 1
fi

# Ensure the preset has a splash option to replace.
if ! grep -q '^default_options=.*--splash' "$PRESET"; then
    echo "ERROR: No existing --splash option in the preset." >&2
    exit 1
fi

# Prepare temporary working copies for rollback.
TEMP_PRESET="$(mktemp)"
TEMP_UKI="$(mktemp)"

trap 'rm -f "$TEMP_PRESET" "$TEMP_UKI"' EXIT

cp "$PRESET" "$TEMP_PRESET"
sudo cp "$UKI" "$TEMP_UKI"

# Preserve the original configuration and UKI once.
sudo mkdir -p "$BACKUP_DIR"
sudo cp -n "$PRESET" "$PRESET_BACKUP"
sudo cp -n "$UKI" "$BACKUP_DIR/$(basename "$UKI").backup"

# Install the splash image.
sudo install -D -m 0644 "$SPLASH_SOURCE" "$SPLASH_DEST"

# Update the preset while preserving other options.
sed -E \
    's|(--splash[[:space:]]+)[^"]+|\1/etc/boot-splash/jinx-splash.bmp|' \
    "$PRESET" > "$TEMP_PRESET"

sudo install -m 0644 "$TEMP_PRESET" "$PRESET"

# Rebuild the UKI.
if ! sudo mkinitcpio -P; then
    echo "ERROR: UKI rebuild failed. Restoring previous files." >&2
    sudo install -m 0644 "$TEMP_PRESET" "$PRESET" # replaced below
    sudo cp "$BACKUP_DIR/$(basename "$UKI").backup" "$UKI"
    exit 1
fi

# Verify that the rebuilt UKI contains a splash section.
if ! sudo objdump -h "$UKI" | grep -q '\.splash'; then
    echo "ERROR: No .splash section found. Restoring previous UKI." >&2
    sudo cp "$TEMP_UKI" "$UKI"
    exit 1
fi

printf "JINX boot splash installed successfully!\n"

