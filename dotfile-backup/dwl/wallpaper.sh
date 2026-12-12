#!/usr/bin/env bash
# Cycle or set wallpapers in alphabetical order for dwl using swaybg.
# Usage:
#   wallpaper.sh next               - switch to next wallpaper in order
#   wallpaper.sh prev               - switch to previous wallpaper in order
#   wallpaper.sh restore [fallback] - restore saved wallpaper (or fallback / first)
#   wallpaper.sh set <file>         - set a specific wallpaper and save it
#   wallpaper.sh current            - print current wallpaper path

set -euo pipefail

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Pictures/wallpaper}"
STATE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/dwl-wallpaper"
LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/dwl-wallpaper.lock"

mkdir -p "$(dirname "$STATE_FILE")"

# Prevent overlapping switches when pressing keybind rapidly
exec 9>"$LOCK_FILE"
flock -x 9

get_wallpapers() {
    find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.bmp' -o -iname '*.gif' \) \
        -print0 | LC_ALL=C sort -z
}

detect_current() {
    if [[ -f "$STATE_FILE" ]]; then
        local saved
        saved="$(<"$STATE_FILE")"
        if [[ -f "$saved" ]]; then
            printf '%s\n' "$saved"
            return 0
        fi
    fi

    # Fallback: check currently running swaybg command line
    local cmdline
    cmdline="$(pgrep -ax swaybg | head -n1 || true)"
    if [[ "$cmdline" =~ -i[[:space:]]+([^[:space:]]+) ]]; then
        printf '%s\n' "${BASH_REMATCH[1]}"
        return 0
    fi

    return 1
}

apply_wallpaper() {
    local target="$1"
    if [[ ! -f "$target" ]]; then
        echo "wallpaper.sh: file not found: $target" >&2
        exit 1
    fi

    local -a old_pids=()
    mapfile -t old_pids < <(pgrep -x swaybg || true)

    # Start new swaybg before killing old ones to avoid a black flash
    nohup swaybg -m fill -i "$target" </dev/null >/dev/null 2>&1 &
    local new_pid=$!

    sleep 0.25

    for pid in "${old_pids[@]}"; do
        if [[ -n "$pid" && "$pid" != "$new_pid" ]]; then
            kill "$pid" 2>/dev/null || true
        fi
    done

    printf '%s\n' "$target" >"$STATE_FILE"
}

action="${1:-next}"

case "$action" in
    next|prev)
        mapfile -d '' -t wallpapers < <(get_wallpapers)
        count="${#wallpapers[@]}"
        if (( count == 0 )); then
            echo "wallpaper.sh: no wallpapers found in $WALLPAPER_DIR" >&2
            exit 1
        fi

        current="$(detect_current || true)"
        idx=-1
        for i in "${!wallpapers[@]}"; do
            if [[ "${wallpapers[$i]}" == "$current" ]]; then
                idx="$i"
                break
            fi
        done

        if [[ "$action" == "next" ]]; then
            if (( idx < 0 )); then
                next_idx=0
            else
                next_idx=$(( (idx + 1) % count ))
            fi
        else
            if (( idx < 0 )); then
                next_idx=$(( count - 1 ))
            else
                next_idx=$(( (idx - 1 + count) % count ))
            fi
        fi

        apply_wallpaper "${wallpapers[$next_idx]}"
        ;;
    restore)
        fallback="${2:-}"
        if [[ -f "$STATE_FILE" ]] && [[ -f "$(<"$STATE_FILE")" ]]; then
            target="$(<"$STATE_FILE")"
        elif [[ -n "$fallback" && -f "$fallback" ]]; then
            target="$fallback"
        else
            mapfile -d '' -t wallpapers < <(get_wallpapers)
            if (( ${#wallpapers[@]} == 0 )); then
                echo "wallpaper.sh: no wallpapers found in $WALLPAPER_DIR" >&2
                exit 1
            fi
            target="${wallpapers[0]}"
        fi
        apply_wallpaper "$target"
        ;;
    set)
        if [[ $# -lt 2 ]]; then
            echo "Usage: $0 set <path>" >&2
            exit 1
        fi
        apply_wallpaper "$2"
        ;;
    current)
        detect_current || echo "none"
        ;;
    *)
        echo "Usage: $0 {next|prev|restore [fallback]|set <path>|current}" >&2
        exit 1
        ;;
esac
