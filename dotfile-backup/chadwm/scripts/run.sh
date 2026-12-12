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

feh --bg-fill "$HOME/Pictures/wallpaper/flowers-18.jpg" &

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

pkill -f 'chadwm/scripts/bar.sh' 2>/dev/null
dash "$SCRIPT_DIR/bar.sh" &

while command -v chadwm >/dev/null 2>&1; do
    chadwm && continue || break
done
