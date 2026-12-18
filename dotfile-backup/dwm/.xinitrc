#!/bin/sh
export PATH="$HOME/.local/bin:$PATH"
export NO_AT_BRIDGE=1
unset NIXOS_OZONE_WL

if [ -z "$DBUS_SESSION_BUS_ADDRESS" ] && command -v dbus-launch >/dev/null 2>&1; then
    eval $(dbus-launch --sh-syntax --exit-with-session)
fi

# Notifications
if command -v dunst >/dev/null 2>&1 && ! pgrep -x dunst >/dev/null 2>&1; then
    dunst &
fi

# Wallpaper
if command -v feh >/dev/null 2>&1 && [ -f "$HOME/Pictures/wallpaper/greymountain.jpg" ]; then
    feh --bg-fill "$HOME/Pictures/wallpaper/greymountain.jpg" &
fi

# Start dwm status bar
pkill -f '/dwm-bar' 2>/dev/null
if command -v dwm-bar >/dev/null 2>&1; then
    dwm-bar &
elif [ -x "$HOME/Projects/thirdparty/dwm/dwm-bar" ]; then
    "$HOME/Projects/thirdparty/dwm/dwm-bar" &
fi

exec dwm
