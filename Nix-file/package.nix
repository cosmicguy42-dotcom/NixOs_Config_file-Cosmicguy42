{ pkgs, inputs, ... }:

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
  # ----------------------------------------------------------------------------
  # System Packages Configuration
  # ----------------------------------------------------------------------------
  environment.systemPackages = with pkgs; [
    # --- Web Browsers ---
    librewolf
    zen-browser-pkg
    helium-pkg

    # --- Messages & Communication ---
    discord
    signal-desktop

    # --- Productivity & Office ---
    libreoffice

    # --- Media, Gaming & Notes ---
    spotify
    pkgs.termusic 
    steam
    obsidian
    krita

    # --- Terminal UI (TUI) ---
    cava
    peaclock
    cowsay
    ttyper
    fastfetch

    # --- Code & Text Editors ---
    neovim
    emacs-pgtk
    vscodium

    # --- Version Control ---
    lazygit
    git

    # --- Terminal ---
    kitty
    ghostty

    # --- Hypr Desktop Ecosystem ---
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
    waypaper                 # GUI wallpaper selector
    hyprpaper                # Alternative Wayland wallpaper utility
    hyprlock                 # Screen locker
    hypridle                 # Idle daemon for auto-sleep / auto-lock
    swaylock-effects         # Screen locker with effects
    wl-clipboard             # Wayland CLI clipboard utilities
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
    sddm-astronaut            # SDDM Theme
    gnome-themes-extra # Fournit Adwaita-dark
    glib               # Fournit la commande gsettings
    gsettings-desktop-schemas

    # --- GUI Utilities & File Management ---
    kdePackages.dolphin      # KDE File Manager
    kdePackages.ark          # Archive manager
    nautilus                 # GNOME File Manager
    qimgv                    # Image Viewer
    mpv                      # Video Player
    yazi                     # Terminal File Manager

    # --- Essential CLI Utilities ---
    gcc
    nmap
    glow
    mdcat
    bat
    multimarkdown
    shellcheck
    cifs-utils
    curl
    wget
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


  ];
  fonts.packages = with pkgs; [
    symbola
    nerd-fonts.symbols-only # Use 'nerdfonts' instead if on an older Nix channel
  ];
}
