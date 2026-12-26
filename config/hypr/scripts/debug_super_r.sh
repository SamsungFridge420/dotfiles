#!/bin/bash
# Debug script to see what happens when SUPER+R is pressed

LOGFILE="/tmp/super_r_debug.log"
echo "[$(date)] SUPER+R script started" >> "$LOGFILE"
echo "[$(date)] PID: $$" >> "$LOGFILE"
echo "[$(date)] PPID: $PPID" >> "$LOGFILE"
echo "[$(date)] PWD: $PWD" >> "$LOGFILE"
echo "[$(date)] PATH: $PATH" >> "$LOGFILE"

# Kill existing hyprlax
echo "[$(date)] Killing existing hyprlax" >> "$LOGFILE"
pkill hyprlax >>"$LOGFILE" 2>&1

# Start hyprlax with nohup and disown
echo "[$(date)] Starting hyprlax with nohup" >> "$LOGFILE"
nohup hyprlax -c /home/icarus/.config/hyprlax/config.toml >>"$LOGFILE" 2>&1 &
HYPRLAX_PID=$!
echo "[$(date)] Hyprlax PID: $HYPRLAX_PID" >> "$LOGFILE"

# Disown the process
disown $HYPRLAX_PID
echo "[$(date)] Disowned hyprlax" >> "$LOGFILE"

# Give it a moment to start
sleep 0.5

# Check if hyprlax is running
if pgrep -x hyprlax > /dev/null; then
    echo "[$(date)] Hyprlax is running: $(pgrep -x hyprlax)" >> "$LOGFILE"
else
    echo "[$(date)] Hyprlax is NOT running" >> "$LOGFILE"
fi

# Reload Hyprland
echo "[$(date)] Reloading Hyprland" >> "$LOGFILE"
hyprctl reload >>"$LOGFILE" 2>&1

echo "[$(date)] Script finished" >> "$LOGFILE"