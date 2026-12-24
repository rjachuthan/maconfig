#!/bin/bash

# Caffeine Module - Plugin
#   caffeine.plugin.sh              update the cup icon
#   caffeine.plugin.sh click        dim the screen, or restore it

source "${CONFIG_DIR:-$HOME/.config/sketchybar}/config.sh"

ICON_AWAKE=󰅶   # md-coffee
ICON_ASLEEP=󰛊  # md-coffee_outline

BRIGHTNESS="$NATIVE_DIR/brightness"
DIM_LEVEL=0.01   # Lowest level that is not black (0 turns the backlight off)
DIM_LIMIT=0.10   # At or below this level the screen counts as dimmed
GRACE=6          # Seconds; longer than the gap plus one update_freq

# Caffeine holds its sleep assertion for about 8s and renews it every 10s. The
# assertion is absent for 2-3s in each cycle, so a single check is not enough:
# count Caffeine as on for GRACE seconds after the assertion was last seen
is_awake() {
  local now seen
  now=$(date +%s)
  if pmset -g assertions | grep -q '(Caffeine):.*"Caffeine prevents sleep"'; then
    save_state caffeine_seen "$now"
    return 0
  fi
  seen=$(load_state caffeine_seen 0)
  (( now - seen <= GRACE ))
}

# True only while our saved level exists and the screen is still low, so a
# change with the brightness keys makes the next click dim again
is_dimmed() {
  [[ -n "$(load_state dim_restore)" ]] || return 1
  local level
  level=$("$BRIGHTNESS") || return 1
  awk -v l="$level" -v max="$DIM_LIMIT" 'BEGIN { exit !(l <= max) }'
}

update() {
  if is_awake; then
    update_item caffeine icon="$ICON_AWAKE" icon.color="$WHITE"
  else
    update_item caffeine icon="$ICON_ASLEEP" icon.color="$GREY"
  fi
}

# Restore always works; dim only while Caffeine is on
click() {
  if is_dimmed; then
    "$BRIGHTNESS" "$(load_state dim_restore)" && save_state dim_restore ""
  elif is_awake; then
    local level
    level=$("$BRIGHTNESS") || return 1
    save_state dim_restore "$level"
    "$BRIGHTNESS" "$DIM_LEVEL"
  fi
}

case "$1" in
  click) click ;;
  *) update ;;
esac
