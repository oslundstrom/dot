#!/bin/sh
# Wraps i3status:
#   1. Replaces WIFI_ICON with an icon matching the wifi signal strength.
#   2. Inserts screen brightness before the volume block.
#   3. Inserts dark/light mode (darkmode) and keyboard layout (xkb-switch)
#      before the clock.

# Refresh the bar immediately when the keyboard layout changes
if command -v xkb-switch >/dev/null; then
  parent=$$
  xkb-switch -W | while read -r _; do
    kill -0 "$parent" 2>/dev/null || break
    pkill -USR1 -x i3status
  done &
fi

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
    mode=$(darkmode status 2>/dev/null)
    if [ -n "$mode" ]; then
      if [ "$mode" = light ]; then icon='󰖙'; else icon='󰖔'; fi
      blk="{\"name\":\"theme\",\"markup\":\"pango\",\"full_text\":\"<span color='#D9857E' size='large'>$icon</span> <span bgcolor='#D9857E' foreground='black'> $mode </span>\"}"
      case "$line" in
        *'{"name":"tztime"'*) line="${line%%\{\"name\":\"tztime\"*}${blk},{\"name\":\"tztime\"${line#*\{\"name\":\"tztime\"}" ;;
      esac
    fi
    kb=$(xkb-switch -p 2>/dev/null)
    if [ -n "$kb" ]; then
      blk="{\"name\":\"layout\",\"markup\":\"pango\",\"full_text\":\"<span color='#F2AD94' size='large'></span> <span bgcolor='#F2AD94' foreground='black'> $kb </span>\"}"
      case "$line" in
        *'{"name":"tztime"'*) line="${line%%\{\"name\":\"tztime\"*}${blk},{\"name\":\"tztime\"${line#*\{\"name\":\"tztime\"}" ;;
      esac
    fi
    echo "$line"
  done
)
