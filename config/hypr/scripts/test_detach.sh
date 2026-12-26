#!/bin/bash
setsid nohup hyprlax -c /home/icarus/.config/hyprlax.config.toml </dev/null >/dev/null 2>&1 &
disown
sleep 1