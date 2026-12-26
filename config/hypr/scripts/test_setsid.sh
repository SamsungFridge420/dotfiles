#!/bin/bash
setsid sh -c '
  pkill hyprlax >/dev/null 2>&1
  hyprlax -c /home/icarus/.config/hyprlax/config.toml &
  sleep 0.5
  hyprctl reload
' &
disown
exit 0