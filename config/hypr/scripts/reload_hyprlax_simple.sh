#!/bin/bash
# Simple reload script: kill hyprlax, start it, wait, reload Hyprland, wait

# Rate limiting - 3 seconds between reloads
NOW=$(date +%s)
LAST="$HOME/.hyprlax_last_run"
if [ -f "$LAST" ]; then
    ELAPSED=$((NOW - $(cat "$LAST")))
    if [ $ELAPSED -lt 3 ]; then
        notify-send 'Hyprlax reload cooldown' 'Please wait 3 seconds between reloads' -t 2000
        exit 0
    fi
fi

# Kill existing hyprlax
pkill hyprlax >/dev/null 2>&1

# Start hyprlax with config
hyprlax -c /home/icarus/.config/hyprlax/config.toml &

# Give it a moment to start
sleep 0.5

# Reload Hyprland (this restarts the compositor)
hyprctl reload

# Wait for Hyprland to fully restart
sleep 2

# Update last run time
echo $NOW > "$HOME/.hyprlax_last_run"

# Send notification
notify-send 'Hyprlax & Hyprland reloaded' 'Wallpaper layers restored' -t 3000 &