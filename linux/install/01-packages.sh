for list in base desktop apps; do
    grep -v '^\s*#' "$REPO_DIR/packages/$list.txt" | grep -v '^\s*$' \
        | sudo pacman -S --needed --noconfirm -
done
