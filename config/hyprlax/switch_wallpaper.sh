#!/bin/bash
# Wallpaper switcher for hyprlax multi-layer wallpapers

SETS_DIR="$HOME/.config/hyprlax/sets"
CONFIG_LINK="$HOME/.config/hyprlax/config.toml"
CURRENT_FILE="$HOME/.config/hyprlax/current_set"

# Get list of available sets
if [ ! -d "$SETS_DIR" ]; then
    notify-send "Error" "Wallpaper sets directory not found: $SETS_DIR" -u critical
    exit 1
fi

# Get available sets (without .toml extension)
mapfile -t sets < <(ls "$SETS_DIR"/*.toml 2>/dev/null | xargs -I{} basename {} .toml)

if [ ${#sets[@]} -eq 0 ]; then
    notify-send "Error" "No wallpaper sets found in $SETS_DIR" -u critical
    exit 1
fi

# Get current set
if [ -f "$CURRENT_FILE" ]; then
    current_set=$(cat "$CURRENT_FILE")
else
    # Default to first set if no current file
    current_set="${sets[0]}"
fi

# Find index of current set
current_index=-1
for i in "${!sets[@]}"; do
    if [[ "${sets[$i]}" == "$current_set" ]]; then
        current_index=$i
        break
    fi
done

# If current set not found in list, use first set
if [ $current_index -eq -1 ]; then
    current_index=0
    current_set="${sets[0]}"
fi

# If there's only one set, just reload hyprlax
if [ ${#sets[@]} -eq 1 ]; then
    # Save current set (should be the only one)
    echo "${sets[0]}" > "$CURRENT_FILE"
    
    # Notify user
    notify-send "Wallpaper Reloaded" "Refreshed: ${sets[0]}" -t 2000
    
    # Reload hyprlax immediately
    pkill hyprlax >/dev/null 2>&1
    hyprlax -c "$CONFIG_LINK" &
    exit 0
fi

# Calculate next index (wrap around)
next_index=$(( (current_index + 1) % ${#sets[@]} ))
next_set="${sets[$next_index]}"

# Switch to next set
ln -sf "$SETS_DIR/$next_set.toml" "$CONFIG_LINK"

# Save current set
echo "$next_set" > "$CURRENT_FILE"

# Notify user
notify-send "Wallpaper Changed" "Switched to: $next_set" -t 2000

# Optional: Reload hyprlax immediately (uncomment if you want instant change)
pkill hyprlax >/dev/null 2>&1
hyprlax -c "$CONFIG_LINK" &
