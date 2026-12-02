#!/usr/bin/env bash
# Rofi power menu — Nothing light rice

set -euo pipefail

theme="$HOME/.config/rofi/powermenu.rasi"

lock="Lock"
suspend="Suspend"
logout="Logout"
reboot="Reboot"
shutdown="Shutdown"

chosen=$(printf '%s\n' "$lock" "$suspend" "$logout" "$reboot" "$shutdown" |
    rofi -dmenu -i -theme "$theme" -p "Power")

[[ -z "$chosen" ]] && exit 0

confirm() {
    local answer
    answer=$(printf 'Yes\nNo' | rofi -dmenu -i -theme "$theme" -p "Confirm" -mesg "Are you sure?")
    [[ "$answer" == "Yes" ]]
}

case "$chosen" in
    "$lock") hyprlock ;;
    "$suspend") systemctl suspend ;;
    "$logout") confirm && hyprctl dispatch 'hl.dsp.exit()' ;;
    "$reboot") confirm && systemctl reboot ;;
    "$shutdown") confirm && systemctl poweroff ;;
esac
