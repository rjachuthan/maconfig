#!/bin/bash

# Caffeine Module - Item Configuration
# Full white cup while Caffeine keeps the Mac awake, grey outline cup when not.
# Click while awake to dim the screen; click again to restore it.

CAFFEINE_PLUGIN="$MODULE_DIR/system/caffeine.plugin.sh"

sketchybar --add item caffeine right \
           --set caffeine script="$CAFFEINE_PLUGIN" \
                 click_script="$CAFFEINE_PLUGIN click" \
                 icon.font="$NERD_FONT:Regular:16.0" \
                 icon.padding_left=8 \
                 icon.padding_right=4 \
                 label.drawing=off \
                 padding_left=0 \
                 padding_right=0 \
                 update_freq=2 \
                 updates=on \
           --subscribe caffeine system_woke
