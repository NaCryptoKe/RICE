# read from base.txt, desktop.txt, and apps.txt
for list in base desktop apps; do
    # First grep: Remove comments.
    # Second grep: Remove empty lines.
    grep -v '^\s*#' "$REPO_DIR/packages/$list.txt" | grep -v '^\s*$' \
        | sudo pacman -S --needed --noconfirm -
done
