#!/bin/bash

# Wrapper script to ensure only one instance of the wallpaper selector runs at a time

APP_NAME="hyprquickpaper_wallpaper_selector"
PID_FILE="/tmp/${APP_NAME}.pid"

# Function to check if another instance is running
check_instance() {
    if [[ -f "$PID_FILE" ]]; then
        local old_pid=$(cat "$PID_FILE" 2>/dev/null)
        if [[ -n "$old_pid" ]] && ps -p "$old_pid" > /dev/null 2>&1; then
            # Verify it's actually our application
            if ps -p "$old_pid" -o comm= 2>/dev/null | grep -qE "(qml|qmlscene)"; then
                # Additional check: see if the process has our QML file in its command line
                if ps -p "$old_pid" -o args= 2>/dev/null | grep -q "shell.qml"; then
                    echo "Wallpaper selector is already running (PID: $old_pid)"
                    return 0  # Instance is running
                fi
            fi
        fi
        # Stale PID file, remove it
        rm -f "$PID_FILE"
    fi
    return 1  # No instance running
}

# Function to save our PID
save_pid() {
    echo "$$" > "$PID_FILE"
}

# Function to cleanup on exit
cleanup() {
    rm -f "$PID_FILE"
}
trap cleanup EXIT

# Main logic
if check_instance; then
    echo "Error: Wallpaper selector is already running. Only one instance allowed."
    exit 1
fi

# Save our PID
save_pid

# Generate thumbnails upfront to prevent visual flashing
echo "Generating wallpaper thumbnails..."
bash "/home/icarus/.config/quickshell/hyprquickpaper/cache.sh" "/home/icarus/.config/quickshell/hyprquickpaper"
echo "Thumbnail generation complete."

# Launch the wallpaper selector
echo "Launching wallpaper selector..."
qml "/home/icarus/.config/quickshell/hyprquickpaper/shell.qml"

# Note: The cleanup trap will remove the PID file when this script exits
