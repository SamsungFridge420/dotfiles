#!/usr/bin/env bash
# List all windows with an icon and title, output one per line
hyprctl clients -j | jq -r '.[] | "🪟 \(.title) \(.address)"' | sort
