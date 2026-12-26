#!/bin/bash
echo "[test_actual] Starting test" >> /tmp/test_actual.log
date >> /tmp/test_actual.log

# Kill existing hyprlax
echo "[test_actual] Killing hyprlax" >> /tmp/test_actual.log
pkill hyprlax >> /tmp/test_actual.log 2>&1

# Start hyprlax with the ACTUAL config file (which is a symlink)
echo "[test_actual] Starting hyprlax with symlink config" >> /tmp/test_actual.log
hyprlax -c /home/icarus/.config/hyprlax/config.toml >> /tmp/test_actual.log 2>&1 &
echo "[test_actual] Started hyprlax with PID: $!" >> /tmp/test_actual.log
sleep 1

# Check if it's running
if pgrep -x hyprlax > /dev/null; then
    echo "[test_actual] hyprlax IS running: $(pgrep -x hyprlax)" >> /tmp/test_actual.log
else
    echo "[test_actual] hyprlax is NOT running" >> /tmp/test_actual.log
fi

# List layers
echo "[test_actual] Listing layers:" >> /tmp/test_actual.log
hyprlax ctl list >> /tmp/test_actual.log 2>&1

# Reload Hyprland
echo "[test_actual] Reloading Hyprland" >> /tmp/test_actual.log
hyprctl reload >> /tmp/test_actual.log 2>&1

# Wait a bit
sleep 2

# Check if hyprlax is still running after reload
if pgrep -x hyprlax > /dev/null; then
    echo "[test_actual] hyprlax STILL running after reload: $(pgrep -x hyprlax)" >> /tmp/test_actual.log
else
    echo "[test_actual] hyprlax is NOT running after reload" >> /tmp/test_actual.log
fi

# List layers again
echo "[test_actual] Listing layers after reload:" >> /tmp/test_actual.log
hyprlax ctl list >> /tmp/test_actual.log 2>&1

echo "[test_actual] Test finished" >> /tmp/test_actual.log