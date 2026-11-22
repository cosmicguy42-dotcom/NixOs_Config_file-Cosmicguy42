#!/bin/sh

export PATH="$HOME/.local/bin:$PATH"

unset NIXOS_OZONE_WL

[ -f "$HOME/.config/chadwm/.Xresources" ] && xrdb -merge "$HOME/.config/chadwm/.Xresources"
[ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"


picom --config ~/.config/picom/picom.conf &

feh --bg-fill "$HOME/Pictures/Wallpaper/flowering-rain.png" &
~/.fehbg &


setxkbmap -layout us,fr -option "" -option grp:alt_shift_toggle
xset r rate 200 50 &
picom &
dunst &
nm-applet &

dash "$HOME/.config/chadwm/scripts/bar.sh" &
while type chadwm >/dev/null 2>&1; do chadwm && continue || break; done
