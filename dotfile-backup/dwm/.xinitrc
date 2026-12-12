#!/bin/sh
export PATH="$HOME/.local/bin:$PATH"
export NO_AT_BRIDGE=1
unset NIXOS_OZONE_WL

if [ -z "$DBUS_SESSION_BUS_ADDRESS" ] && command -v dbus-launch >/dev/null 2>&1; then
    eval $(dbus-launch --sh-syntax --exit-with-session)
fi

# Start PipeWire audio server only if not already managed by systemd
if ! pgrep -x pipewire >/dev/null 2>&1; then
    pipewire &
fi

feh --bg-fill "$HOME/Pictures/wallpaper/greymountain.jpg" &

pkill -f '/dwm-bar' 2>/dev/null
if command -v dwm-bar >/dev/null 2>&1; then
    dwm-bar &
elif [ -x "$HOME/dev/thirdparty/dwm/dwm-bar" ]; then
    "$HOME/dev/thirdparty/dwm/dwm-bar" &
fi

exec dwm
