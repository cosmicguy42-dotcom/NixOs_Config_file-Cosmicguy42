# ==============================================================================
# Home Manager Configuration: home.nix (User: mwx)
# ==============================================================================

{ config, lib, pkgs, inputs, ... }:

let
  zen-browser-pkg = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default;
  helium-pkg = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;
  noctalia-shell-pkg = (pkgs.noctalia-shell.override {
    noctalia-qs = pkgs.noctalia-qs.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        echo '#include "monitor.hpp"' >> src/wayland/hyprland/ipc/connection.hpp
        echo '#include "workspace.hpp"' >> src/wayland/hyprland/ipc/connection.hpp
        echo '#include "hyprland_toplevel.hpp"' >> src/wayland/hyprland/ipc/connection.hpp
        echo '#include "monitor.hpp"' >> src/x11/i3/ipc/controller.hpp
        echo '#include "workspace.hpp"' >> src/x11/i3/ipc/controller.hpp
        echo '#include "metadata.hpp"' >> src/services/pipewire/defaults.hpp
        echo '#include "node.hpp"' >> src/services/pipewire/defaults.hpp
        echo '#include "node.hpp"' >> src/services/pipewire/device.hpp
        echo '#include "qml.hpp"' >> src/services/pipewire/peak.hpp
        echo '#include "qml.hpp"' >> src/services/pipewire/spectrum.hpp
      '';
    });
  }).overrideAttrs (old: {
    # Fix Qt 6.12 collision between QtQuick.Color (QQuickColor) and qs.Commons.Color
    postPatch = (old.postPatch or "") + ''
      mv Commons/Color.qml Commons/NColor.qml
      find . -name '*.qml' -exec sed -i -E \
        -e 's/\bColor\.(m[A-Z]|resolve|smartAlpha|adaptiveOpacity|colorKeyModel|isTransitioning)/NColor.\1/g' \
        -e 's/\btarget: Color\b/target: NColor/g' \
        {} +

      # Remove background pill/box around workspace numbers and color text instead
      sed -i -E \
        -e '/^    color: \{$/,/^    \}$/c\    color: "transparent"' \
        -e 's/NColor\.mOnHover/NColor.mHover/g' \
        -e 's/NColor\.mOnError/NColor.mError/g' \
        -e 's/NColor\.resolveOnColorKey\(focusedColor\)/NColor.resolveColorKey(focusedColor)/g' \
        -e 's/NColor\.resolveOnColorKey\(occupiedColor\)/NColor.resolveColorKey(occupiedColor)/g' \
        -e 's/NColor\.resolveOnColorKey\(emptyColor\)/Qt.alpha(NColor.resolveColorKey(emptyColor), 0.4)/g' \
        -e 's/visible: effectsActive && workspace\.isFocused/visible: false/g' \
        Modules/Bar/Extras/WorkspacePill.qml

      # Disable 2.2x active pill width/height expansion
      sed -i -E \
        -e 's/const factor = isActive \? 2\.2 : 1;/const factor = 1;/g' \
        Modules/Bar/Widgets/Workspace.qml
    '';
  });
in
{
  home.username = "mwx";
  home.homeDirectory = "/home/mwx";
  home.stateVersion = "26.05";

  # Let Home Manager manage itself
  programs.home-manager.enable = true;

  # ----------------------------------------------------------------------------
  # User Packages (Moved from package.nix)
  # ----------------------------------------------------------------------------
  home.packages = with pkgs; [
    # --- Web Browsers ---
    librewolf
    helium-pkg

    # --- Messages & Communication ---
    discord
    signal-desktop

    # --- Productivity & Office ---
    libreoffice

    # --- Media, Gaming, Art & Notes ---
    spotify
    steam
    prismlauncher
    obsidian
    krita
    mypaint

    # --- Terminal UI (TUI) & Fun CLI ---
    cava
    peaclock
    cowsay
    figlet
    pfetch
    pipes
    pipes-rs
    bluetui
    ttyper
    fastfetch

    # --- Code & Text Editors ---
    emacs-pgtk
    vscodium

    # --- Version Control ---
    git
    lazygit

    # --- Terminal, Shells & Multiplexer ---
    kitty
    foot
    tmux
    zsh
    dash
    starship

    # --- Hypr / Niri / Wayland Desktop Ecosystem ---
    noctalia-shell-pkg
    quickshell
    hyprpicker
    xwayland-satellite       # XWayland outside-of-process bridge for Niri
    fuzzel                   # Minimalist Wayland application launcher
    waybar                   # Wayland status bar
    rofi                     # Application launcher & window switcher
    wofi                     # Alternative Wayland app launcher
    dunst                    # Lightweight notification daemon
    libnotify                # Notification sender (notify-send)
    swaybg                   # Wayland wallpaper manager
    awww                     # Animated Wayland wallpaper daemon
    waypaper                 # GUI wallpaper selector
    hyprpaper                # Alternative Wayland wallpaper utility
    hyprlock                 # Screen locker
    hypridle                 # Idle daemon for auto-sleep / auto-lock
    swaylock-effects         # Screen locker with effects
    wl-clipboard             # Wayland CLI clipboard utilities
    wl-clip-persist          # Keep Wayland clipboard alive after app closes
    wlr-randr                # wlroots output / display configuration (dwl)
    wev                      # Wayland event viewer
    woomer                   # Wayland screen zoomer (dwl)
    grim                     # Screenshot tool for Wayland
    slurp                    # Region selector for grim
    pavucontrol              # Volume control GUI
    brightnessctl            # Screen & keyboard brightness tool
    pamixer                  # PipeWire / PulseAudio CLI volume
    playerctl                # Media player CLI controller
    networkmanagerapplet     # NetworkManager systray (nm-applet)
    kdePackages.polkit-kde-agent-1 # Polkit authentication GUI agent
    (pkgs.symlinkJoin {
      name = "obs-studio";
      paths = [ pkgs.obs-studio ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/obs \
          --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib"
        wrapProgram $out/bin/obs-nvenc-test \
          --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib"
      '';
    })
    inotify-tools
    wlogout
    wl-screenrec

    # --- X11 / dwm / chadwm / st Ecosystem ---
    feh                      # X11 wallpaper setter
    maim                     # X11 screenshot utility
    xclip                    # X11 clipboard CLI
    xcolor                   # X11 color picker
    dmenu                    # Suckless X11 launcher
    picom                    # X11 compositor
    eww                      # ElKowars wacky widgets (chadwm)
    xsetroot                 # X11 root window status (dwm-bar / chadwm bar.sh)
    xrandr                   # X11 display configuration
    xinit                    # startx / xinit support
    xrdb                     # X resources manager

    # --- GUI Utilities & File Management ---
    kdePackages.ark          # Archive manager
    nautilus                 # GNOME File Manager
    lxqt.pcmanfm-qt          # Lightweight Qt File Manager
    qimgv                    # Image Viewer
    mpv                      # Video Player
    yazi                     # Terminal File Manager

    # --- Development, Compilers, Build & Debugging Tools ---
    gcc
    (lib.lowPrio clang)
    (lib.hiPrio clang-tools)
    gnumake
    cmake
    meson
    ninja
    pkg-config
    gdb
    valgrind
    strace
    ltrace
    rustup
    nodejs
    nim
    tree-sitter
    jdk21

    # --- Networking, Sync & Essential CLI Utilities ---
    nmap
    netcat
    i2pd
    rsync
    subversion
    glow
    mdcat
    bat
    multimarkdown
    shellcheck
    tree
    ripgrep
    fd
    jq
    which
    file
    unzip
    zip
    htop
    btop
  ];

  # ----------------------------------------------------------------------------
  # Editor Preferences (Neovim default, keeps ~/.config/nvim free for custom configs)
  # ----------------------------------------------------------------------------
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };
}
