#!/bin/bash
# Wrapper script for SUPER+R keybinding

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

# If we are called with --inner, we run the actual reload logic
if [ "$1" = "--inner" ]; then
    shift   # remove the --inner flag

    # Kill existing hyprlax
    pkill hyprlax >/dev/null 2>&1

    # Start hyprlax detached from this session so it survives Hyprland reload
    setsid nohup hyprlax -c /home/icarus/.config/hyprlax/config.toml </dev/null >/dev/null 2>&1 &
    disown

    # Give hyprlax a moment to start
    sleep 0.5

    # Reload Hyprland (this restarts the compositor)
    hyprctl reload

    # Update last run time
    echo $NOW > "$HOME/.hyprlax_last_run"

    # Send notification (may not be seen if Hyprland reloads quickly, but we try)
    notify-send 'Hyprlax & Hyprland reloaded' 'Wallpaper layers restored' -t 3000 &

    exit 0
fi

# Fork off a new session to run the actual work
setsid "$0" --inner "$@" &
# Exit immediately
exit 0