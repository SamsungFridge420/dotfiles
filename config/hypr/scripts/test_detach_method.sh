#!/bin/bash
# Test the detach method with proper timing and verification

echo "=== Testing detach method ==="

# Kill existing hyprlax
echo "1. Killing existing hyprlax..."
pkill hyprlax >/dev/null 2>&1
sleep 0.5

# Start hyprlax detached
echo "2. Starting hyprlax detached..."
setsid nohup hyprlax -c /home/icarus/.config/hyprlax.config.toml </dev/null >/dev/null 2>&1 &
HYPID=$!
disown
echo "   Started with PID: $HYPID"

# Wait a bit for it to start
echo "3. Waiting for hyprlax to start..."
sleep 2

# Check if it's running
if pgrep -x hyprlax > /dev/null; then
    RUNNING_PID=$(pgrep -x hyprlax)
    echo "4. hyprlax IS running: PID $RUNNING_PID"
else
    echo "4. hyprlax is NOT running"
    exit 1
fi

# Show the layers
echo "5. Listing hyprlax layers:"
hyprlax ctl list

# Now test the reload
echo "6. Reloading Hyprland..."
hyprctl reload

# Wait for reload to complete
echo "7. Waiting for Hyprland to reload..."
sleep 3

# Check if hyprlax is still running after reload
if pgrep -x hyprlax > /dev/null; then
    RUNNING_PID=$(pgrep -x hyprlax)
    echo "8. hyprlax STILL running after reload: PID $RUNNING_PID"
else
    echo "8. hyprlax is NOT running after reload"
    exit 1
fi

# Show layers again
echo "9. Listing hyprlax layers after reload:"
hyprlax ctl list

echo "=== Test completed successfully ==="