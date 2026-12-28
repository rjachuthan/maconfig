#!/bin/bash

# Calendar Module - Item Configuration
# Date plus the local time, grouped into one pill. Click the time for a popup
# with the India and UK times (and the local time when in another country).
# Items are added right-to-left: clock.local, then the date.

sketchybar --add item     clock.local right                           \
           --set clock.local icon.font="$FONT:Heavy:8.5"              \
                          icon.color=$GREY                            \
                          icon.padding_left=0                         \
                          icon.padding_right=5                        \
                          label.font="$FONT:Semibold:13.0"            \
                          label.color=$WHITE                          \
                          label.padding_left=0                        \
                          label.padding_right=0                       \
                          background.drawing=off                      \
                          padding_left=6                              \
                          padding_right=12                            \
                          click_script="sketchybar --set clock.local popup.drawing=toggle" \
                          popup.align=right                           \
                          popup.horizontal=off                        \
                          popup.height=28                             \
                          popup.y_offset=6

# Popup rows: country on the left, day and time right-aligned.
# The plugin fills them in and shows "other" only outside India and the UK.
for row in other india uk; do
  sketchybar --add item   clock.popup.$row popup.clock.local          \
             --set clock.popup.$row                                   \
                          icon.font="$FONT:Medium:12.0"               \
                          icon.color=$GREY                            \
                          icon.width=120                              \
                          icon.align=left                             \
                          icon.padding_left=0                         \
                          icon.padding_right=0                        \
                          label.font="$FONT:Semibold:13.0"            \
                          label.color=$WHITE                          \
                          label.width=80                              \
                          label.align=right                           \
                          label.padding_left=0                        \
                          label.padding_right=0                       \
                          padding_left=14                             \
                          padding_right=14                            \
                          background.drawing=off
done
sketchybar --set clock.popup.other drawing=off                        \
           --set clock.popup.india icon="India"                       \
           --set clock.popup.uk icon="United Kingdom"

sketchybar --add item     calendar right                              \
           --set calendar icon.drawing=off                            \
                          label.font="$FONT:Bold:12.5"                \
                          label.color=$WHITE                          \
                          label.padding_left=12                       \
                          label.padding_right=6                       \
                          padding_left=0                              \
                          padding_right=0                             \
                          update_freq=30                              \
                          script="$MODULE_DIR/ui/calendar.plugin.sh"  \
                          click_script="open -a Calendar"             \
           --subscribe    calendar system_woke                        \
                                                                      \
           --add item     gap.clock right                             \
           --set gap.clock width=6 background.drawing=off icon.drawing=off label.drawing=off padding_left=0 padding_right=0 \
                                                                      \
           --add bracket  clock calendar clock.local                  \
           --set clock    "${pill[@]}"
