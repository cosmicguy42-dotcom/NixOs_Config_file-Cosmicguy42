#!/usr/bin/env dash

# ^c$var^ = fg color
# ^b$var^ = bg color

interval=0

# load colors
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/bar_themes/tundra"

cpu() {
  cpu_val=$(grep -o "^[^ ]*" /proc/loadavg)

  printf "^c$black^ ^b$green^ CPU"
  printf "^c$white^ ^b$grey^ $cpu_val ^b$black^"
}

pkg_updates() {
  updates=$({ timeout 20 xbps-install -un 2>/dev/null || true; } | wc -l) # void

  if [ -z "$updates" ] || [ "$updates" -eq 0 ]; then
    printf "  ^c$green^    Fully Updated"
  else
    printf "  ^c$white^    $updates updates"
  fi
}

battery() {
  val="$(cat /sys/class/power_supply/BAT1/capacity)"
  printf "^c$black^ ^b$red^ BAT"
  printf "^c$white^ ^b$grey^ $val ^b$black^"

}

mem() {
  printf "^c$red^^b$black^  "
  printf "^c$red^ $(free -h | awk '/^Mem/ { print $3 }' | sed s/i//g)"
}

wlan() {
	case "$(cat /sys/class/net/wl*/operstate 2>/dev/null)" in
	up) printf "^c$black^ ^b$blue^ 󰤨 ^d^%s" " ^c$blue^Connected" ;;
	down) printf "^c$black^ ^b$blue^ 󰤭 ^d^%s" " ^c$blue^Disconnected" ;;
	esac
}

volume() {
    # Query PulseAudio/PipeWire via pamixer (or pactl)
    if command -v pamixer >/dev/null 2>&1; then
        mute=$(pamixer --get-mute)
        vol=$(pamixer --get-volume)
    else
        mute=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')
        vol=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '\d+(?=%)' | head -n 1)
    fi

    if [ "$mute" = "true" ] || [ "$mute" = "yes" ] || [ "$vol" -eq 0 ]; then
        printf "^c#f38ba8^ 󰝟 Muted"
    elif [ "$vol" -lt 35 ]; then
        printf "^c#89b4fa^ 󰕿 %s%%" "$vol"
    elif [ "$vol" -lt 70 ]; then
        printf "^c#89b4fa^ 󰖀 %s%%" "$vol"
    else
        printf "^c#89b4fa^ 󰕾 %s%%" "$vol"
    fi
}

clock() {
	printf "^c$black^ ^b$darkblue^ 󱑆 "
	printf "^c$black^^b$blue^ $(date '+%H:%M')  "
}

while true; do

  [ $interval = 0 ] || [ $(($interval % 3600)) = 0 ] && updates=$(pkg_updates)
  interval=$((interval + 1))

  sleep 1 && xsetroot -name "$updates $(cpu) $(battery) $(mem) $(wlan) $(volume) $(clock)"
done
