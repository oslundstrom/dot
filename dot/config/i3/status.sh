#!/bin/sh
# Wraps i3status:
#   1. Replaces WIFI_ICON with an icon matching the wifi signal strength.
#   2. Inserts screen brightness before the volume block.
i3status | (
  read -r line && echo "$line"   # {"version":1}
  read -r line && echo "$line"   # [
  while read -r line; do
    case "$line" in *WIFI_ICON*)
      rest=${line#*WIFI_ICON}; rest=${rest#*\'black\'>}; q=${rest%%\%*}; q=$(echo "$q" | tr -dc 0-9)
      q=${q:-0}
      if   [ "$q" -ge 75 ]; then icon='󰤨'
      elif [ "$q" -ge 50 ]; then icon='󰤥'
      elif [ "$q" -ge 25 ]; then icon='󰤢'
      else                       icon='󰤟'
      fi
      line="${line%%WIFI_ICON*}${icon}${line#*WIFI_ICON}"
    esac
    b=$(brightnessctl -c backlight -m 2>/dev/null | cut -d, -f4)
    if [ -n "$b" ]; then
      blk="{\"name\":\"brightness\",\"markup\":\"pango\",\"full_text\":\"<span color='#DB683B' size='large'></span> <span bgcolor='#DB683B' foreground='black'> $b </span>\"}"
      case "$line" in
        *'{"name":"volume"'*) line="${line%%\{\"name\":\"volume\"*}${blk},{\"name\":\"volume\"${line#*\{\"name\":\"volume\"}" ;;
        ,*) line=",[${blk},${line#,\[}" ;;
        *)  line="[${blk},${line#\[}" ;;
      esac
    fi
    echo "$line"
  done
)
