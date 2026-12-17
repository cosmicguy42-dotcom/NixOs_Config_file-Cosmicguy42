#!/usr/bin/env bash
# ==============================================================================
# Dotfiles, NixOS Config & Suckless Thirdparty Installer
# Repository: NixOs_Config_file-Cosmicguy42
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$SCRIPT_DIR/dotfile-backup"
NIX_DIR="$SCRIPT_DIR/Nix-file"
THIRDPARTY_DIR="$HOME/Projects/thirdparty"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
LOCAL_BIN="$HOME/.local/bin"
PICTURES_DIR="$HOME/Pictures"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.dotfile-backups/$TIMESTAMP"

# Options (unset = prompt interactively)
INSTALL_NIXOS=""
RUN_REBUILD=""
INSTALL_THIRDPARTY=""
ENABLE_BACKUP="true"
BACKUP_CREATED="false"

# Colors
if [[ -t 1 ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    CYAN='\033[0;36m'
    BOLD='\033[1m'
    RESET='\033[0m'
else
    RED='' GREEN='' YELLOW='' BLUE='' CYAN='' BOLD='' RESET=''
fi

info()    { printf "%b[INFO]%b %s\n" "$BLUE" "$RESET" "$*"; }
success() { printf "%b[OK]%b   %s\n" "$GREEN" "$RESET" "$*"; }
warn()    { printf "%b[WARN]%b %s\n" "$YELLOW" "$RESET" "$*"; }
error()   { printf "%b[ERR]%b  %s\n" "$RED" "$RESET" "$*" >&2; }

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Install dotfiles from dotfile-backup/ (and runtime scripts from ~/Projects/thirdparty/),
optionally installing the NixOS configuration from Nix-file/ and building the
suckless tools in ~/Projects/thirdparty/.

Options:
  --dotfiles-only       Install dotfiles only (do not install NixOS config)
  --with-nixos          Install dotfiles AND NixOS config files to /etc/nixos
  --no-rebuild          With --with-nixos, skip running nixos-rebuild switch
  --with-thirdparty     Also build & install suckless tools in ~/Projects/thirdparty/
  --no-thirdparty       Skip building suckless tools in ~/Projects/thirdparty/
  --no-backup           Overwrite existing files without creating backups
  -h, --help            Show this help message
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dotfiles-only)
                INSTALL_NIXOS="false"
                ;;
            --with-nixos)
                INSTALL_NIXOS="true"
                ;;
            --no-rebuild)
                RUN_REBUILD="false"
                ;;
            --with-thirdparty)
                INSTALL_THIRDPARTY="true"
                ;;
            --no-thirdparty)
                INSTALL_THIRDPARTY="false"
                ;;
            --no-backup)
                ENABLE_BACKUP="false"
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                error "Unknown option: $1"
                usage
                exit 1
                ;;
        esac
        shift
    done
}

prompt_options() {
    printf "\n%b%b============================================================%b\n" "$BOLD" "$CYAN" "$RESET"
    printf "%b%b   Cosmicguy42 Dotfiles & NixOS Configuration Installer     %b\n" "$BOLD" "$CYAN" "$RESET"
    printf "%b%b============================================================%b\n\n" "$BOLD" "$CYAN" "$RESET"

    # 1. Choose whether to install NixOS config alongside dotfiles
    if [[ -z "$INSTALL_NIXOS" ]]; then
        printf "%bChoose what you want to install:%b\n" "$BOLD" "$RESET"
        printf "  %b1)%b Dotfiles only\n" "$CYAN" "$RESET"
        printf "  %b2)%b Dotfiles + NixOS configuration (%b/etc/nixos%b)\n\n" "$CYAN" "$RESET" "$BOLD" "$RESET"
        while true; do
            read -r -p "Enter your choice [1/2] (default: 1): " choice
            choice="${choice:-1}"
            case "$choice" in
                1)
                    INSTALL_NIXOS="false"
                    break
                    ;;
                2)
                    INSTALL_NIXOS="true"
                    break
                    ;;
                *)
                    warn "Please enter 1 or 2."
                    ;;
            esac
        done
    fi

    # 2. If installing NixOS config, ask whether to run nixos-rebuild switch
    if [[ "$INSTALL_NIXOS" == "true" && -z "$RUN_REBUILD" ]]; then
        read -r -p "Run 'sudo nixos-rebuild switch --flake /etc/nixos#nixos' after copying? [Y/n]: " rebuild_ans
        rebuild_ans="${rebuild_ans:-Y}"
        if [[ "$rebuild_ans" =~ ^[Yy]$ ]]; then
            RUN_REBUILD="true"
        else
            RUN_REBUILD="false"
        fi
    fi

    # 3. Ask whether to build & install suckless tools in ~/Projects/thirdparty/
    if [[ -z "$INSTALL_THIRDPARTY" ]]; then
        read -r -p "Build & install suckless tools in ~/Projects/thirdparty/ (dwm, dwl, st, chadwm)? [y/N]: " tp_ans
        tp_ans="${tp_ans:-N}"
        if [[ "$tp_ans" =~ ^[Yy]$ ]]; then
            INSTALL_THIRDPARTY="true"
        else
            INSTALL_THIRDPARTY="false"
        fi
    fi

    printf "\n"
}

backup_path() {
    local target="$1"
    [[ "$ENABLE_BACKUP" == "true" ]] || return 0
    if [[ -e "$target" || -L "$target" ]]; then
        local rel="${target#"$HOME"/}"
        local backup_target="$BACKUP_DIR/$rel"
        mkdir -p "$(dirname "$backup_target")"
        cp -a "$target" "$backup_target"
        BACKUP_CREATED="true"
    fi
}

copy_file() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"
    backup_path "$dst"

    # Remove existing symlink (e.g. read-only Home Manager symlink into /nix/store)
    if [[ -L "$dst" ]]; then
        rm -f "$dst"
    fi

    cp -a "$src" "$dst"
}

sync_dir() {
    local src_dir="$1"
    local dst_dir="$2"

    if [[ ! -d "$src_dir" ]]; then
        warn "Source directory missing, skipping: $src_dir"
        return 0
    fi

    mkdir -p "$dst_dir"

    while IFS= read -r -d '' item; do
        local rel="${item#"$src_dir"/}"
        local dst="$dst_dir/$rel"
        if [[ -d "$item" && ! -L "$item" ]]; then
            mkdir -p "$dst"
        else
            copy_file "$item" "$dst"
        fi
    done < <(find "$src_dir" -mindepth 1 -not -path '*/.git*' -print0)
}

install_dotfiles() {
    info "Installing dotfiles into $HOME..."

    # Standard ~/.config/<name> directories
    local config_dirs=(
        cava
        doom
        fastfetch
        fish
        fontconfig
        foot
        gtk-3.0
        gtk-4.0
        hypr
        mango
        niri
        noctalia
        nvim
        picom
        rofi
        waybar
        waypaper
    )

    for dir in "${config_dirs[@]}"; do
        if [[ -d "$DOTFILES_DIR/$dir" ]]; then
            sync_dir "$DOTFILES_DIR/$dir" "$CONFIG_HOME/$dir"
            success "Installed $dir -> $CONFIG_HOME/$dir"
        fi
    done

    # Kitty (stored as kitty_conf -> ~/.config/kitty)
    if [[ -d "$DOTFILES_DIR/kitty_conf" ]]; then
        sync_dir "$DOTFILES_DIR/kitty_conf" "$CONFIG_HOME/kitty"
        success "Installed kitty_conf -> $CONFIG_HOME/kitty"
    fi

    # Starship (stored as starship/starship.toml -> ~/.config/starship.toml)
    if [[ -f "$DOTFILES_DIR/starship/starship.toml" ]]; then
        copy_file "$DOTFILES_DIR/starship/starship.toml" "$CONFIG_HOME/starship.toml"
        success "Installed starship.toml -> $CONFIG_HOME/starship.toml"
    fi

    # GTK 2 (stored as gtk-2.0/.gtkrc-2.0 -> ~/.gtkrc-2.0)
    if [[ -f "$DOTFILES_DIR/gtk-2.0/.gtkrc-2.0" ]]; then
        copy_file "$DOTFILES_DIR/gtk-2.0/.gtkrc-2.0" "$HOME/.gtkrc-2.0"
        success "Installed .gtkrc-2.0 -> $HOME/.gtkrc-2.0"
    fi

    # User helper scripts (stored as scripts/* -> ~/.local/bin/)
    if [[ -d "$DOTFILES_DIR/scripts" ]]; then
        mkdir -p "$LOCAL_BIN"
        for script in "$DOTFILES_DIR/scripts"/*; do
            if [[ -f "$script" ]]; then
                local name
                name="$(basename "$script")"
                copy_file "$script" "$LOCAL_BIN/$name"
                chmod +x "$LOCAL_BIN/$name"
                success "Installed $name -> $LOCAL_BIN/$name"
            fi
        done
    fi

    # Wallpapers -> ~/Pictures/wallpaper (+ convenience symlinks for Wallpaper / Wallpapers)
    if [[ -d "$DOTFILES_DIR/wallpaper" ]]; then
        sync_dir "$DOTFILES_DIR/wallpaper" "$PICTURES_DIR/wallpaper"
        success "Installed wallpaper -> $PICTURES_DIR/wallpaper"

        # Symlink alternate casings referenced by waypaper (Wallpaper) & noctalia (Wallpapers)
        for alias_name in Wallpaper Wallpapers; do
            local alias_path="$PICTURES_DIR/$alias_name"
            if [[ ! -e "$alias_path" && ! -L "$alias_path" ]]; then
                ln -s "$PICTURES_DIR/wallpaper" "$alias_path"
                success "Linked $alias_path -> $PICTURES_DIR/wallpaper"
            fi
        done
    fi

    # Runtime configs & scripts for suckless tools stored in ~/Projects/thirdparty/
    if [[ -d "$THIRDPARTY_DIR/dwl" ]]; then
        for script in autostart.sh reload.sh wallpaper.sh; do
            if [[ -f "$THIRDPARTY_DIR/dwl/$script" ]]; then
                copy_file "$THIRDPARTY_DIR/dwl/$script" "$CONFIG_HOME/dwl/$script"
                chmod +x "$CONFIG_HOME/dwl/$script"
            fi
        done
        success "Installed dwl scripts -> $CONFIG_HOME/dwl"
    fi

    if [[ -d "$THIRDPARTY_DIR/dwm" ]]; then
        if [[ -f "$THIRDPARTY_DIR/dwm/.xinitrc" ]]; then
            copy_file "$THIRDPARTY_DIR/dwm/.xinitrc" "$HOME/.xinitrc"
            chmod +x "$HOME/.xinitrc"
            success "Installed dwm .xinitrc -> $HOME/.xinitrc"
        fi
        if [[ -f "$THIRDPARTY_DIR/dwm/dwm-bar" ]]; then
            mkdir -p "$LOCAL_BIN"
            copy_file "$THIRDPARTY_DIR/dwm/dwm-bar" "$LOCAL_BIN/dwm-bar"
            chmod +x "$LOCAL_BIN/dwm-bar"
            success "Installed dwm-bar -> $LOCAL_BIN/dwm-bar"
        fi
    fi

    if [[ -d "$THIRDPARTY_DIR/chadwm" ]]; then
        for subdir in eww rofi scripts; do
            if [[ -d "$THIRDPARTY_DIR/chadwm/$subdir" ]]; then
                sync_dir "$THIRDPARTY_DIR/chadwm/$subdir" "$CONFIG_HOME/chadwm/$subdir"
            fi
        done
        if [[ -f "$THIRDPARTY_DIR/chadwm/.Xresources" ]]; then
            copy_file "$THIRDPARTY_DIR/chadwm/.Xresources" "$CONFIG_HOME/chadwm/.Xresources"
            copy_file "$THIRDPARTY_DIR/chadwm/.Xresources" "$HOME/.Xresources"
        fi
        success "Installed chadwm runtime files -> $CONFIG_HOME/chadwm (and ~/.Xresources)"
    fi

    # Ensure executable permissions on helper scripts
    local exec_scripts=(
        "$CONFIG_HOME/hypr/scripts/screenshot.sh"
        "$CONFIG_HOME/mango/scripts/mango-helper.sh"
        "$CONFIG_HOME/rofi/powermenu.sh"
        "$CONFIG_HOME/chadwm/scripts/run.sh"
        "$CONFIG_HOME/chadwm/scripts/bar.sh"
        "$CONFIG_HOME/chadwm/scripts/fetch"
        "$CONFIG_HOME/chadwm/eww/scripts/fetch"
        "$CONFIG_HOME/chadwm/eww/scripts/system"
        "$CONFIG_HOME/chadwm/eww/scripts/timer"
    )
    for script in "${exec_scripts[@]}"; do
        if [[ -f "$script" ]]; then
            chmod +x "$script"
        fi
    done

    mkdir -p "$PICTURES_DIR/Screenshots"
}

install_nixos_config() {
    info "Installing NixOS configuration from $NIX_DIR -> /etc/nixos..."

    if [[ ! -d "$NIX_DIR" ]]; then
        error "Nix-file directory not found: $NIX_DIR"
        return 1
    fi

    local nix_files=(config.nix home.nix flake.nix flake.lock)

    if [[ "$ENABLE_BACKUP" == "true" ]]; then
        local nix_backup="/etc/nixos/backup-$TIMESTAMP"
        info "Backing up existing /etc/nixos files to $nix_backup (hardware-configuration.nix is untouched)..."
        sudo mkdir -p "$nix_backup"
        for f in "${nix_files[@]}"; do
            if [[ -e "/etc/nixos/$f" ]]; then
                sudo cp -a "/etc/nixos/$f" "$nix_backup/$f"
            fi
        done
    fi

    for f in "${nix_files[@]}"; do
        if [[ -f "$NIX_DIR/$f" ]]; then
            sudo cp "$NIX_DIR/$f" "/etc/nixos/$f"
            success "Installed $f -> /etc/nixos/$f"
        else
            warn "Missing $NIX_DIR/$f, skipping."
        fi
    done

    if [[ "$RUN_REBUILD" == "true" ]]; then
        info "Running sudo nixos-rebuild switch --flake /etc/nixos#nixos..."
        sudo nixos-rebuild switch --flake /etc/nixos#nixos
        success "NixOS system rebuilt and switched!"
    else
        info "Skipping nixos-rebuild. Run later with: sudo nixos-rebuild switch --flake /etc/nixos#nixos"
    fi
}

build_suckless_tool() {
    local name="$1"
    local dir="$2"

    if [[ ! -f "$dir/Makefile" ]]; then
        warn "Makefile not found for $name in $dir, skipping."
        return 0
    fi

    info "Building & installing $name from $dir..."
    if [[ -f /etc/NIXOS ]] && command -v nix-shell >/dev/null 2>&1 && [[ -f "$dir/shell.nix" ]]; then
        (
            cd "$dir"
            nix-shell --run "make clean && make install"
        )
        success "Built & installed $name into $LOCAL_BIN (via nix-shell)"
    else
        (
            cd "$dir"
            sudo make PREFIX=/usr/local clean install
        )
        success "Built & installed $name into /usr/local/bin (via sudo make clean install)"
    fi
}

install_thirdparty() {
    if [[ ! -d "$THIRDPARTY_DIR" ]]; then
        warn "Thirdparty directory not found: $THIRDPARTY_DIR, skipping."
        return 0
    fi

    info "Building & installing suckless tools from $THIRDPARTY_DIR..."
    mkdir -p "$LOCAL_BIN"

    build_suckless_tool "dwm"    "$THIRDPARTY_DIR/dwm"
    build_suckless_tool "dwl"    "$THIRDPARTY_DIR/dwl/src"
    build_suckless_tool "st"     "$THIRDPARTY_DIR/st"
    build_suckless_tool "chadwm" "$THIRDPARTY_DIR/chadwm/chadwm"
}

main() {
    parse_args "$@"
    prompt_options

    if [[ "$INSTALL_NIXOS" == "true" ]]; then
        install_nixos_config
        printf "\n"
    fi

    install_dotfiles

    if [[ "$INSTALL_THIRDPARTY" == "true" ]]; then
        printf "\n"
        install_thirdparty
    fi

    printf "\n%b%bAll done!%b\n" "$BOLD" "$GREEN" "$RESET"
    if [[ "$BACKUP_CREATED" == "true" ]]; then
        info "Backups of replaced files were saved to: $BACKUP_DIR"
    fi
}

main "$@"
