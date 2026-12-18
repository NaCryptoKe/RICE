if sudo systemctl enable --now NetworkManager; then
    printf "NetworkManager enabled and started successfully!\n"
else
    printf "ERROR: Failed to enable/start NetworkManager.\n" >&2
    exit 1
fi
