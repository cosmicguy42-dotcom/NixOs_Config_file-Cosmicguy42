#!/usr/bin/env sh
# =============================================================================
# MangoWC Helper Script (~/.config/mango/scripts/mango-helper.sh)
# Handles layout mode switching notifications, keyboard layout notifications,
# screenshots, and config/bar reloading.
# =============================================================================

case "$1" in
    kb-notify)
        pkill -f "mmsg watch keyboardlayout" 2>/dev/null
        last=""
        mmsg watch keyboardlayout 2>/dev/null | while IFS= read -r line; do
            layout=$(printf '%s\n' "$line" | jq -r '.layout // empty' 2>/dev/null)
            if [ -n "$layout" ] && [ "$layout" != "$last" ]; then
                if [ -n "$last" ]; then
                    notify-send -u low -t 1500 -h string:x-dunst-stack-tag:kb-layout "Keyboard Layout" "$layout"
                fi
                last="$layout"
            fi
        done
        ;;

    switch-layout)
        mmsg dispatch switch_layout >/dev/null 2>&1
        sym=$(mmsg get all-monitors 2>/dev/null | jq -r '.all_monitors[]? | select(.active == true) | .layout_symbol // empty' | head -n 1)
        case "$sym" in
            S)  label="Scroller (Niri-like)" ;;
            DW) label="Dwindle (Hyprland-like)" ;;
            T)  label="Tile (Master-Stack)" ;;
            M)  label="Monocle" ;;
            G)  label="Grid" ;;
            K)  label="Deck" ;;
            CT) label="Center Tile" ;;
            *)  label="${sym:-Switched}" ;;
        esac
        notify-send -u low -t 1500 -h string:x-dunst-stack-tag:wm-layout "Layout Mode" "$label"
        ;;

    screenshot)
        DIR="$HOME/Pictures/Screenshots"
        mkdir -p "$DIR"
        FILE="$DIR/Screenshot from $(date +'%Y-%m-%d %H-%M-%S').png"
        case "$2" in
            region)
                GEOM=$(slurp) || exit 0
                grim -g "$GEOM" "$FILE" && wl-copy < "$FILE"
                ;;
            window)
                GEOM=$(mmsg get focusing-client 2>/dev/null | jq -r '"\(.x),\(.y) \(.width)x\(.height)"')
                if [ -n "$GEOM" ] && [ "$GEOM" != "null,null nullxnull" ]; then
                    grim -g "$GEOM" "$FILE" && wl-copy < "$FILE"
                else
                    grim "$FILE" && wl-copy < "$FILE"
                fi
                ;;
            full|*)
                grim "$FILE" && wl-copy < "$FILE"
                ;;
        esac
        ;;

    reload)
        mmsg dispatch reload_config >/dev/null 2>&1
        pkill -USR2 waybar || waybar &
        ;;
esac
