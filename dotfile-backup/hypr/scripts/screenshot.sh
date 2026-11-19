#!/usr/bin/env bash
# Usage: screenshot.sh region|window|full
# Saves to ~/Pictures/Screenshots and copies to clipboard.
#
# With fractional scaling (e.g. 1.2) a logical coordinate like x=333 maps to
# physical pixel 399.6, so grim has to resample the image -> blurry result.
# We snap the region outward to the nearest logical grid that maps onto whole
# physical pixels (multiples of 5 at scale 1.2), so grim copies pixels 1:1.

set -euo pipefail

dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/Screenshot from $(date '+%Y-%m-%d %H-%M-%S').png"

snap() {
	# $1 = "x,y wxh" (logical) -> prints snapped geometry
	local scale
	scale=$(hyprctl monitors -j | jq -r '[.[].scale] | max')
	awk -v g="$1" -v s="$scale" 'BEGIN {
		split(g, a, /[, x]/); x = a[1]; y = a[2]; w = a[3]; h = a[4]
		# smallest step n such that n*scale is an integer
		for (n = 1; n <= 120; n++) { v = n * s; if (v - int(v + 0.5) < 1e-6 && int(v + 0.5) - v < 1e-6) break }
		x1 = int(x / n) * n; y1 = int(y / n) * n
		x2 = x + w; y2 = y + h
		x2 = (x2 % n) ? (int(x2 / n) + 1) * n : x2
		y2 = (y2 % n) ? (int(y2 / n) + 1) * n : y2
		printf "%d,%d %dx%d\n", x1, y1, x2 - x1, y2 - y1
	}'
}

case "${1:-region}" in
region)
	geom=$(slurp) || exit 0
	grim -g "$(snap "$geom")" "$file"
	;;
window)
	geom=$(hyprctl activewindow -j | jq -r 'if .at then "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" else empty end')
	[ -n "$geom" ] || exit 0
	grim -g "$(snap "$geom")" "$file"
	;;
full)
	grim "$file"
	;;
esac

wl-copy --type image/png <"$file"
