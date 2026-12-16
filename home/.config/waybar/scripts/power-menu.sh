#!/usr/bin/env bash
# dmenu-style power menu for waybar, shown with fuzzel
choice=$(printf '%s\n' "lock" "suspend" "logout" "reboot" "shutdown" \
  | fuzzel --dmenu --prompt "power> " --lines 5 --width 20)

case "$choice" in
  lock)     pidof hyprlock || hyprlock ;;
  suspend)  systemctl suspend ;;
  logout)   hyprctl dispatch exit ;;
  reboot)   systemctl reboot ;;
  shutdown) systemctl poweroff ;;
esac
