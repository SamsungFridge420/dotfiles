#!/bin/bash
echo "TEST_SUPER_R_START" > /tmp/super_r_test.log
date >> /tmp/super_r_test.log
pkill hyprlax >> /tmp/super_r_test.log 2>&1
sleep 0.5
hyprctl reload >> /tmp/super_r_test.log 2>&1
echo "Hyprland reload done" >> /tmp/super_r_test.log
sleep 1.5
hyprlax -c /home/icarus/.config/hyprlax/config.toml >> /tmp/super_r_test.log 2>&1 &
echo $! >> /tmp/super_r_test.log
echo "TEST_SUPER_R_END" >> /tmp/super_r_test.log