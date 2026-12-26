#!/bin/bash
# Wait for Hyprland to fully restart (compositor up)
for i in {1..30}; do
    if hyprctl monitors >/dev/null 2>&1; then
        break
    fi
    sleep 0.2
done

# Kill any existing hyprlax
pkill hyprlax >/dev/null 2>&1

# Start hyprlax with the configuration
hyprlax -c /home/icarus/.config/hyprlax/config.toml &

# Update last run time
echo $NOW > "$HOME/.hyprlax_last_run"

# Send notification
notify-send 'Hyprlax restarted' 'Wallpaper layers restored' -t 3000 &

# Clean up wrapper script
rm -f "$0"
