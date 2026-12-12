#!/bin/sh
# dwl autostart script
# Edit this file to change your default wallpaper or startup apps without recompiling dwl.

DEFAULT_WALLPAPER="$HOME/Pictures/wallpaper/flowers-18.jpg"

# Restore the last wallpaper picked by wallpaper.sh (or fall back to DEFAULT_WALLPAPER).
# To always force DEFAULT_WALLPAPER on startup, change "restore" to "set":
"$HOME/.config/dwl/wallpaper.sh" restore "$DEFAULT_WALLPAPER" &

# Status bar
pkill -x waybar 2>/dev/null
waybar &

# PipeWire audio (start manually only when not managed by systemd)
if ! pgrep -x pipewire >/dev/null 2>&1; then
    pipewire &
fi
