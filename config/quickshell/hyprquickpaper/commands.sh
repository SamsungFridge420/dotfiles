#!/bin/bash
echo "[$(date)] === commands.sh started ===" >> /tmp/hyprquickpaper_debug.log
echo "[$(date)] Arguments received: $#" >> /tmp/hyprquickpaper_debug.log
for i in "$@"; do
    echo "[$(date)]   Arg: $i" >> /tmp/hyprquickpaper_debug.log
done

echo "[$(date)] commands.sh called with args: $@" >> /tmp/hyprquickpaper_debug.log

# Enhanced commands.sh for hyprquickpaper - handles .preset files with proper mutual exclusion
# between hyprlax (parallax) and awwww (direct image) display systems.

LOG_FILE="/tmp/hyprquickpaper_commands.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Initialize log
echo "[$TIMESTAMP] === commands.sh started ===" >> "$LOG_FILE"
echo "[$TIMESTAMP] Arguments received: $#" >> "$LOG_FILE"
for i in "$@"; do
    echo "[$TIMESTAMP]   Arg: '$i'" >> "$LOG_FILE"
done

# Check if file path was provided
if [ $# -eq 0 ]; then
    echo "[$TIMESTAMP] ERROR: No file path provided" >> "$LOG_FILE"
    notify-send "Error" "No file path provided to wallpaper switcher" -u critical
    exit 1
fi

FILE_PATH="$1"
echo "[$TIMESTAMP] Processing file path: $FILE_PATH" >> "$LOG_FILE"

# Check if file exists
if [ ! -f "$FILE_PATH" ]; then
    echo "[$TIMESTAMP] ERROR: File does not exist: $FILE_PATH" >> "$LOG_FILE"
    notify-send "Error" "File not found: $(basename "$FILE_PATH")" -u critical
    exit 1
fi

echo "[$TIMESTAMP] File exists: confirmed" >> "$LOG_FILE"

# Read the content of the .preset file
PRESET_CONTENT=$(cat "$FILE_PATH")
echo "[$TIMESTAMP] Preset file content length: ${#PRESET_CONTENT} chars" >> "$LOG_FILE"

# Check if the preset content points to an existing file
if [ -f "$PRESET_CONTENT" ]; then
    echo "[$TIMESTAMP] Preset content points to existing file: $PRESET_CONTENT" >> "$LOG_FILE"
    
    # Check if it's a hyprlax config (.toml file)
    if [[ "$PRESET_CONTENT" == *.toml ]]; then
        echo "[$TIMESTAMP] Detected .preset file pointing to TOML config - using hyprlax for parallax effect" >> "$LOG_FILE"
        
        # Pause awwww daemon to prevent interference with hyprlax
        echo "[$TIMESTAMP] Pausing awwww daemon..." >> "$LOG_FILE"
        awwww pause >/dev/null 2>&1
        AWWW_PAUSE_RESULT=$?
        if [ $AWWW_PAUSE_RESULT -ne 0 ]; then
            echo "[$TIMESTAMP] Warning: Failed to pause awwww daemon (may not be running)" >> "$LOG_FILE"
        fi
        
        echo "[$TIMESTAMP] Hyprlax config file exists: confirmed" >> "$LOG_FILE"
        
        # Kill any existing hyprlax processes
        echo "[$TIMESTAMP] Killing existing hyprlax processes..." >> "$LOG_FILE"
        pkill hyprlax >/dev/null 2>&1
        KILL_RESULT=$?
        echo "[$TIMESTAMP] pkill returned: $KILL_RESULT" >> "$LOG_FILE"
        
        # Small delay to ensure processes are terminated
        sleep 0.5
        
        # Start hyprlax with the preset configuration
        echo "[$TIMESTAMP] Starting hyprlax with config: $PRESET_CONTENT" >> "$LOG_FILE"
        hyprlax -c "$PRESET_CONTENT" &
        HYPERLAX_PID=$!
        echo "[$TIMESTAMP] Started hyprlax with PID: $HYPERLAX_PID" >> "$LOG_FILE"
        
        # Verify it started
        sleep 1
        if pgrep hyprlax > /dev/null; then
            echo "[$TIMESTAMP] hyprlax started successfully" >> "$LOG_FILE"
            notify-send "Wallpaper Changed" "Loaded parallax preset: $(basename "$FILE_PATH" .preset)" -t 2000
            echo "[$TIMESTAMP] Notification sent: Loaded parallax preset: $(basename "$FILE_PATH" .preset)" >> "$LOG_FILE"
        else
            echo "[$TIMESTAMP] ERROR: hyprlax failed to start" >> "$LOG_FILE"
            notify-send "Error" "Failed to start hyprlax with preset: $(basename "$FILE_PATH" .preset)" -u critical
            exit 1
        fi
        
    # Check if it's an image file
    elif [[ "$PRESET_CONTENT" == *.jpeg || "$PRESET_CONTENT" == *.jpg || "$PRESET_CONTENT" == *.png || "$PRESET_CONTENT" == *.gif ]]; then
        echo "[$TIMESTAMP] Detected .preset file pointing to image file - using awww or direct display" >> "$LOG_FILE"
        
        # Kill any existing hyprlax processes to prevent interference with awwww
        echo "[$TIMESTAMP] Killing existing hyprlax processes..." >> "$LOG_FILE"
        pkill hyprlax >/dev/null 2>&1
        KILL_RESULT=$?
        echo "[$TIMESTAMP] pkill returned: $KILL_RESULT" >> "$LOG_FILE"
        
        # Small delay to ensure processes are terminated
        sleep 0.5
        
        echo "[$TIMESTAMP] Image file exists: confirmed" >> "$LOG_FILE"
        
        # Use awwww to display the image directly
        echo "[$TIMESTAMP] Displaying image via awwww: $PRESET_CONTENT" >> "$LOG_FILE"
        WWW="www"
        a${WWW} img "$PRESET_CONTENT" -t random --transition-duration 0.5
        AWWW_RESULT=$?
        
        if [ $AWWW_RESULT -eq 0 ]; then
            echo "[$TIMESTAMP] awwww command completed successfully" >> "$LOG_FILE"
            notify-send "Wallpaper Changed" "Displayed image: $(basename "$PRESET_CONTENT")" -t 2000
            echo "[$TIMESTAMP] Notification sent: Displayed image: $(basename "$PRESET_CONTENT")" >> "$LOG_FILE"
        else
            echo "[$TIMESTAMP] ERROR: awwww command failed with exit code: $AWWW_RESULT" >> "$LOG_FILE"
            notify-send "Error" "Failed to display image via awwww: $(basename "$PRESET_CONTENT")" -u critical
            exit 1
        fi
        
    else
        # Existing file but unrecognized type
        echo "[$TIMESTAMP] ERROR: Unrecognized file type in preset. Content: $PRESET_CONTENT" >> "$LOG_FILE"
        notify-send "Error" "Invalid preset content: must point to .toml config or image file" -u critical
        exit 1
    fi
    
else
    # Preset content does not point to an existing file - check if it's direct TOML content
    echo "[$TIMESTAMP] Preset content does not point to existing file - checking for direct TOML content" >> "$LOG_FILE"
    
    # Check if content looks like TOML (contains layer definitions)
    if [[ "$PRESET_CONTENT" == *"[[global.layers]]"* ]]; then
        echo "[$TIMESTAMP] Detected direct TOML content in preset - using hyprlax with embedded config" >> "$LOG_FILE"
        
        # Pause awwww daemon to prevent interference with hyprlax
        echo "[$TIMESTAMP] Pausing awwww daemon..." >> "$LOG_FILE"
        awwww pause >/dev/null 2>&1
        AWWW_PAUSE_RESULT=$?
        if [ $AWWW_PAUSE_RESULT -ne 0 ]; then
            echo "[$TIMESTAMP] Warning: Failed to pause awwww daemon (may not be running)" >> "$LOG_FILE"
        fi
        
        # Use a fixed temporary file location to avoid leaving multiple temp files
        TEMP_TOML="/tmp/hyprquickpaper_current.toml"
        echo "$PRESET_CONTENT" > "$TEMP_TOML"
        echo "[$TIMESTAMP] Wrote content to temporary TOML file: $TEMP_TOML" >> "$LOG_FILE"
        
        # Kill any existing hyprlax processes
        echo "[$TIMESTAMP] Killing existing hyprlax processes..." >> "$LOG_FILE"
        pkill hyprlax >/dev/null 2>&1
        KILL_RESULT=$?
        echo "[$TIMESTAMP] pkill returned: $KILL_RESULT" >> "$LOG_FILE"
        
        # Small delay to ensure processes are terminated
        sleep 0.5
        
        # Start hyprlax with the temporary configuration
        echo "[$TIMESTAMP] Starting hyprlax with embedded config: $TEMP_TOML" >> "$LOG_FILE"
        hyprlax -c "$TEMP_TOML" &
        HYPERLAX_PID=$!
        echo "[$TIMESTAMP] Started hyprlax with PID: $HYPERLAX_PID" >> "$LOG_FILE"
        
        # Verify it started
        sleep 1
        if pgrep hyprlax > /dev/null; then
            echo "[$TIMESTAMP] hyprlax started successfully" >> "$LOG_FILE"
            notify-send "Wallpaper Changed" "Loaded parallax preset: $(basename "$FILE_PATH" .preset)" -t 2000
            echo "[$TIMESTAMP] Notification sent: Loaded parallax preset: $(basename "$FILE_PATH" .preset)" >> "$LOG_FILE"
        else
            echo "[$TIMESTAMP] ERROR: hyprlax failed to start with embedded config" >> "$LOG_FILE"
            notify-send "Error" "Failed to start hyprlax with preset: $(basename "$FILE_PATH" .preset)" -u critical
            exit 1
        fi
        
        # Note: We keep the temporary file for potential reuse until next wallpaper change
        # It will be overwritten next time we need to process direct TOML content
        
    else
        # Not a file path and not recognizable TOML content
        echo "[$TIMESTAMP] ERROR: Unrecognized preset content. Content: $PRESET_CONTENT" >> "$LOG_FILE"
        notify-send "Error" "Invalid preset content: must point to .toml config, image file, or contain direct TOML configuration" -u critical
        exit 1
    fi
fi

# Final verification for hyprlax processes (if applicable)
if [[ "$PRESET_CONTENT" == *.toml ]] || [[ "$PRESET_CONTENT" == *"[[global.layers]]"* ]]; then
    FINAL_COUNT=$(pgrep hyprlax | wc -l)
    echo "[$TIMESTAMP] Final hyprlax process count: $FINAL_COUNT" >> "$LOG_FILE"
    if [ "$FINAL_COUNT" -eq 1 ]; then
        echo "[$TIMESTAMP] SUCCESS: Exactly one hyprlax process running" >> "$LOG_FILE"
        FINAL_PID=$(pgrep hyprlax)
        echo "[$TIMESTAMP] hyprlax PID: $FINAL_PID" >> "$LOG_FILE"
    else
        echo "[$TIMESTAMP] WARNING: Expected 1 hyprlax process, got $FINAL_COUNT" >> "$LOG_FILE"
        pgrep hyprlax >> "$LOG_FILE" 2>/dev/null
    fi
fi

echo "[$TIMESTAMP] === commands.sh completed successfully ===" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"
