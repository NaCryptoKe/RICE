mkdir -p "$HOME/.config"

for dir in "$REPO_DIR"/config/*/; do
    name="$(basename "$dir")"
    target="$HOME/.config/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        mv "$target" "$target.bak.$(date +%s)"
    fi
    ln -sfn "$dir" "$target"
done
