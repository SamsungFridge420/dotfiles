#!/bin/bash
# Test script using subshell and background

(
  # Kill existing hyprlax
  pkill hyprlax >/dev/null 2>&1

  # Start hyprlax
  hyprlax -c /home/icarus/.config/hyprlax/config.toml &

  # Give it a moment to start
  sleep 0.5

  # Reload Hyprland
  hyprctl reload

) &> /dev/null &

disown

exit 0