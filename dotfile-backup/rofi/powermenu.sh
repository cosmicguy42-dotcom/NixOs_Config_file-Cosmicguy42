#!/usr/bin/env bash

# Toggle off if rofi is already open
if pkill -x rofi; then
    exit 0
fi

# Define the options
LOCK="  Lock"
LOGOUT="󰍃  Logout"
SUSPEND="󰒲  Suspend"
REBOOT="󰑓  Reboot"
SHUTDOWN="󰐥  Shutdown"

options="$LOCK\n$LOGOUT\n$SUSPEND\n$REBOOT\n$SHUTDOWN"

# Launch rofi
chosen=$(echo -e "$options" | rofi -x11 -normal-window -dmenu -i -theme ~/.config/rofi/power-theme.rasi -p "Session")

# Execute the chosen command
case $chosen in
    $LOCK)
        hyprlock ;;
    $LOGOUT)
        niri msg action quit ;;
    $SUSPEND)
        systemctl suspend ;;
    $REBOOT)
        systemctl reboot ;;
    $SHUTDOWN)
        systemctl poweroff ;;
esac

