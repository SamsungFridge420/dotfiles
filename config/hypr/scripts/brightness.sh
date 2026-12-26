#!/bin/bash
# Brightness control: F5 down, F6 up
# Changes screen brightness by 10% per press and shows a 1-second notification

DEVICE="intel_backlight"
STEP_PCT="10%"

if [[ "$1" == "up" ]]; then
    brightnessctl -d "$DEVICE" set "+${STEP_PCT}" >/dev/null 2>&1
else
    brightnessctl -d "$DEVICE" set "${STEP_PCT}-" >/dev/null 2>&1
fi

# Get current brightness as percentage
current=$(brightnessctl -d "$DEVICE" -m 2>/dev/null | awk -F',' '{print $4}' | tr -d '%')

# Show notification that auto-disappears after 1 second
if [[ -n "$current" ]]; then
    notify-send -t 1000 -h string:x-canonical-private-synchronous:brightness \
        "Brightness: ${current}%" \
        "Screen $1 by 10%" 2>/dev/null
fi
