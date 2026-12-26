#!/bin/bash
# Simple test script for SUPER+R

# Kill existing hyprlax
pkill hyprlax >/dev/null 2>&1

# Start hyprlax with nohup and disown to survive Hyprland reload
nohup hyprlax -c /home/icarus/.config/hyprlax/config.toml >/dev/null 2>&1 &

# Disown the process so it's not killed when the parent shell exits
disown

# Give hyprlax a moment to start
sleep 0.5

# Reload Hyprland (this restarts the compositor)
hyprctl reload