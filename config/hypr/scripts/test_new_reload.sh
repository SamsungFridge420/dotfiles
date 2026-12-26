#!/bin/bash
# Test script for SUPER+R

# Kill existing hyprlax
pkill hyprlax >/dev/null 2>&1

# Start hyprlax in a completely detached way
setsid nohup hyprlax -c /home/icarus/.config/hyprlax/config.toml </dev/null >/dev/null 2>&1 &

# Give it a moment to start
sleep 0.5

# Reload Hyprland
hyprctl reload