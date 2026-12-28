#!/bin/bash

# Calendar Module - Plugin
# Updates the date, the local clock and the time zone popup

source "$CONFIG_DIR/config.sh"

ZONEINFO="/usr/share/zoneinfo"

# Country code of the system time zone. The time also comes from that zone, so
# the country tag and the time always agree. A zone that zone.tab does not list
# (an old alias) falls back to the location that the weather module detected.
local_country() {
  local zone cc
  zone=$(readlink /etc/localtime)
  zone="${zone#*/zoneinfo/}"
  case "$zone" in
    Asia/Calcutta) echo "IN"; return ;;
    GB)            echo "GB"; return ;;
  esac
  cc=$(awk -F'\t' -v z="$zone" '!/^#/ && $3 == z { print $1; exit }' "$ZONEINFO/zone.tab")
  [[ -z "$cc" ]] && cc=$(load_state weather_last_location | jq -r '.country_code // empty' 2>/dev/null)
  echo "$cc" | tr '[:lower:]' '[:upper:]'
}

update() {
  local cc tag name other="off"
  cc=$(local_country)
  case "$cc" in
    IN) tag="IST" ;;
    GB) tag="UK" ;;
    *)
      tag="${cc:-$(date '+%Z')}"
      name=$(awk -F'\t' -v c="$cc" '!/^#/ && $1 == c { print $2; exit }' "$ZONEINFO/iso3166.tab")
      name="${name:-Local}"
      other="on"
      ;;
  esac

  sketchybar --set calendar label="$(date '+%a %-d %b')" \
             --set clock.local icon="$tag" label="$(date '+%H:%M')" \
             --set clock.popup.other drawing="$other" icon="$name" label="$(date '+%a %H:%M')" \
             --set clock.popup.india label="$(TZ="Asia/Kolkata" date '+%a %H:%M')" \
             --set clock.popup.uk label="$(TZ="Europe/London" date '+%a %H:%M')"
}

update
