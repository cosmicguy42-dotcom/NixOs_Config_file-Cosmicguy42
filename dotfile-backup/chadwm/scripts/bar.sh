#!/usr/bin/env dash

# ^c$var^ = fg color
# ^b$var^ = bg color

# load Rosé Pine colors
. "$HOME/.config/chadwm/scripts/bar_themes/rosepine"

sep="^b$black^^c$muted^ | "

prev_total=0
prev_idle=0

# Seed initial CPU counters from /proc/stat
read_cpu_stat() {
  awk '/^cpu / {
    idle = $5 + $6
    total = $2 + $3 + $4 + $5 + $6 + $7 + $8 + $9
    print total, idle
    exit
  }' /proc/stat
}

set -- $(read_cpu_stat)
prev_total=${1:-0}
prev_idle=${2:-0}

battery() {
  if [ -r /sys/class/power_supply/BAT1/capacity ]; then
    bat_dir="/sys/class/power_supply/BAT1"
  elif [ -r /sys/class/power_supply/BAT0/capacity ]; then
    bat_dir="/sys/class/power_supply/BAT0"
  else
    return
  fi

  val="$(cat "$bat_dir/capacity")"
  status="$(cat "$bat_dir/status" 2>/dev/null)"
  if [ "$status" = "Charging" ]; then
    printf "^b$black^^c$rose^BAT ^c$white^%s%%+" "$val"
  elif [ "$val" -le 15 ]; then
    printf "^b$black^^c$love^BAT ^c$love^%s%%" "$val"
  else
    printf "^b$black^^c$rose^BAT ^c$white^%s%%" "$val"
  fi
}

ram() {
  val=$(awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {if (t>0) printf "%d", (t-a)*100/t; else print 0}' /proc/meminfo)
  printf "^b$black^^c$rose^RAM ^c$white^%s%%" "$val"
}

audio() {
  vol=$(pamixer --get-volume-human 2>/dev/null)
  if [ -z "$vol" ]; then
    vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk 'NR==1 {for(i=1;i<=NF;i++) if($i ~ /%$/) {print $i; exit}}')
  fi
  if [ "$vol" = "muted" ]; then
    printf "^b$black^^c$rose^VOL ^c$love^MUTE"
  else
    printf "^b$black^^c$rose^VOL ^c$white^%s" "${vol:-0%}"
  fi
}

bluetooth() {
  if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    dev=$(bluetoothctl devices Connected 2>/dev/null | head -n 1 | cut -d ' ' -f 3-)
    if [ -n "$dev" ]; then
      printf "^b$black^^c$rose^BT ^c$white^%s" "$dev"
    else
      printf "^b$black^^c$rose^BT ^c$white^On"
    fi
  else
    printf "^b$black^^c$rose^BT ^c$white^Off"
  fi
}

clock() {
  printf "^b$black^^c$rose^%s " "$(date '+%H:%M')"
}

while true; do
  # Update CPU counters in the main shell (avoid subshell so prev_* persists)
  set -- $(read_cpu_stat)
  cur_total=${1:-0}
  cur_idle=${2:-0}
  diff_total=$((cur_total - prev_total))
  diff_idle=$((cur_idle - prev_idle))
  prev_total=$cur_total
  prev_idle=$cur_idle
  if [ "$diff_total" -gt 0 ]; then
    cpu_pct=$(((diff_total - diff_idle) * 100 / diff_total))
  else
    cpu_pct=0
  fi
  cpu_str="^b$black^^c$rose^CPU ^c$white^${cpu_pct}%"

  xsetroot -name " $(battery)${sep}$(ram)${sep}${cpu_str}${sep}$(audio)${sep}$(bluetooth)${sep}$(clock)"
  sleep 1
done
