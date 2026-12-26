#!/bin/bash
echo "SIMPLE_TEST_START" >> /tmp/simple_test.log
date >> /tmp/simple_test.log
pkill hyprlax >> /tmp/simple_test.log 2>&1
hyprlax -c /home/icarus/.config/hyprlax/config.toml >> /tmp/simple_test.log 2>&1 &
echo $! >> /tmp/simple_test.log
sleep 1
hyprctl reload >> /tmp/simple_test.log 2>&1
echo "SIMPLE_TEST_END" >> /tmp/simple_test.log