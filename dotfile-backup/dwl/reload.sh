#!/usr/bin/env bash
# Reload dwl session components (waybar + wallpaper) without quitting the session.

set -euo pipefail

DEFAULT_WALLPAPER="$HOME/Pictures/wallpaper/flowers-18.jpg"

# Reload waybar
pkill -x waybar 2>/dev/null || true
sleep 0.1
nohup waybar </dev/null >/dev/null 2>&1 &

# Reload current wallpaper
"$HOME/.config/dwl/wallpaper.sh" restore "$DEFAULT_WALLPAPER"
