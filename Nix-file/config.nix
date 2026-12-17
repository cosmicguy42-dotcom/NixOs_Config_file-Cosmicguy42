# ==============================================================================
# NixOS Main Configuration: config.nix
# System-level configuration (User packages & tools moved to ./home.nix)
# ==============================================================================

{
  config,
  lib,
  pkgs,
  modulesPath,
  inputs ? null,
  ...
}:

{
  imports = [
    # Automatically detected hardware modules (do not remove)
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  # Provide default for inputs so this file can be built both with and without Flakes
  _module.args.inputs = lib.mkDefault null;

  # ----------------------------------------------------------------------------
  # 1. Hardware & Kernel Configuration
  # ----------------------------------------------------------------------------
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];
  boot.kernelParams = [
    "i915.enable_psr=0" # Prevent Intel Alder Lake eDP Panel Self Refresh GPU freezes
  ];
  boot.kernel.sysctl."kernel.sysrq" = 1;

  # Root Filesystem (ext4)
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/69958271-ec36-4c0b-bb10-9b4b757e5b85";
    fsType = "ext4";
  };

  # EFI Boot Partition (vfat)
  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/52B6-B25A";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [ ];
  zramSwap.enable = true;

  programs.direnv = {
    enable = true;
    silent = true;
    nix-direnv.enable = true; # Ajoute un système de cache très rapide pour Nix
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # Bluetooth support
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # ----------------------------------------------------------------------------
  # Accélération graphique & GPU Hybride (Intel Alder Lake + NVIDIA RTX 3050)
  # ----------------------------------------------------------------------------
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # Décodage matériel VA-API pour i5-12450H (Alder Lake)
      vpl-gpu-rt
    ];
  };

  # Pilote propriétaire NVIDIA & serveur X11 (pour dwm / chadwm)
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = false; # Pilote propriétaire officiel (recommandé et stable sur RTX 3050)
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    # Mode Hybride (PRIME Offload) :
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      # Adresses PCI de la machine
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # ----------------------------------------------------------------------------
  # 2. Bootloader (UEFI / systemd-boot)
  # ----------------------------------------------------------------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.graceful = true;
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.systemd-boot.configurationLimit = 5;

  # ----------------------------------------------------------------------------
  # 3. Networking
  # ----------------------------------------------------------------------------
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # ----------------------------------------------------------------------------
  # 4. Localization, Timezone & Keyboard
  # ----------------------------------------------------------------------------
  time.timeZone = "Europe/Paris";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  services.xserver.xkb = {
    layout = "fr,us";
    variant = "";
    options = "grp:alt_shift_toggle";
  };
  console.keyMap = "fr";

  # ----------------------------------------------------------------------------
  # 5. Desktop Environment: Niri, Hyprland, Mango, dwl, chadwm, dwm & SDDM
  # ----------------------------------------------------------------------------
  programs.niri.enable = true;
  programs.hyprland.enable = true;
  programs.mango.enable = true;

  # Register custom Wayland (dwl) & X11 (chadwm, dwm) SDDM sessions (~/.local/bin)
  services.displayManager.sessionPackages = [
    (
      (pkgs.runCommand "custom-wm-sessions" { } ''
        mkdir -p $out/share/wayland-sessions $out/share/xsessions

        cat > $out/share/wayland-sessions/dwl.desktop <<'EOF'
        [Desktop Entry]
        Name=dwl
        Comment=dwm for Wayland
        Exec=/bin/sh -lc 'export PATH="$HOME/.local/bin:$PATH"; exec dwl'
        Type=Application
        DesktopNames=dwl
        EOF

        cat > $out/share/xsessions/chadwm.desktop <<'EOF'
        [Desktop Entry]
        Name=chadwm
        Comment=Dynamic window manager (chadwm)
        Exec=/bin/sh -lc 'export PATH="$HOME/.local/bin:$PATH"; unset NIXOS_OZONE_WL; if [ -x "$HOME/.config/chadwm/scripts/run.sh" ]; then exec "$HOME/.config/chadwm/scripts/run.sh"; else exec chadwm; fi'
        Type=Application
        DesktopNames=chadwm
        EOF

        cat > $out/share/xsessions/dwm.desktop <<'EOF'
        [Desktop Entry]
        Name=dwm
        Comment=Dynamic window manager (dwm)
        Exec=/bin/sh -lc 'export PATH="$HOME/.local/bin:$PATH"; unset NIXOS_OZONE_WL; if [ -x "$HOME/.xinitrc" ]; then exec "$HOME/.xinitrc"; else exec dwm; fi'
        Type=Application
        DesktopNames=dwm
        EOF
      '').overrideAttrs
      (_: {
        passthru.providedSessions = [
          "dwl"
          "chadwm"
          "dwm"
        ];
      })
    )
  ];

  # Wayland variables for Electron/Chromium and default browser
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    LIBVA_DRIVER_NAME = "iHD";
    DEFAULT_BROWSER = "${pkgs.librewolf}/bin/librewolf";
    GTK_THEME = "Adwaita-dark";
  };

  # System fallback MIME associations (keeps ~/.config/mimeapps.list writable)
  xdg.mime = {
    enable = true;
    defaultApplications = {
      "text/html" = "librewolf.desktop";
      "text/xml" = "librewolf.desktop";
      "application/xhtml+xml" = "librewolf.desktop";
      "x-scheme-handler/http" = "librewolf.desktop";
      "x-scheme-handler/https" = "librewolf.desktop";
      "x-scheme-handler/about" = "librewolf.desktop";
      "x-scheme-handler/unknown" = "librewolf.desktop";
    };
  };

  # SDDM Display / Login Manager
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "sddm-astronaut-theme";
    extraPackages = [ pkgs.sddm-astronaut ];
  };
  services.displayManager.defaultSession = "niri";

  # Bluetooth management GUI service (blueman-applet)
  services.blueman.enable = true;

  # Security / Polkit authentication
  security.polkit.enable = true;

  # XDG Portals
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-gnome
    ];
  };

  programs.dconf.enable = true;

  # Flatpak support
  services.flatpak.enable = true;

  # ----------------------------------------------------------------------------
  # 6. Audio & Printing (PipeWire)
  # ----------------------------------------------------------------------------
  services.printing.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ----------------------------------------------------------------------------
  # 7. User Accounts
  # ----------------------------------------------------------------------------
  users.users."mwx" = {
    isNormalUser = true;
    description = "mwx";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "wireshark"
    ];
    shell = pkgs.fish;
  };

  # ----------------------------------------------------------------------------
  # 8. Nix & Package Management Settings + Zero-Friction Rust/Crypto/Net Env
  # ----------------------------------------------------------------------------
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  environment.localBinInPath = true;

  # Minimal system-wide packages (User apps are in ./home.nix)
  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    cifs-utils
    sddm-astronaut
    gnome-themes-extra
    glib
    gsettings-desktop-schemas
  ];

  # Dynamic linker support for prebuilt binaries & Rust proc-macros/targets
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      openssl
      nettle
      gmp
      libsodium
      sqlite
      xz
      zstd
      zlib
      bzip2
      libpcap
      pcsclite
      curl
      libssh2
      libGL
      libGLU
      freeglut
      libx11
      libxrandr
      libxext
      libxft
      libxinerama
      imlib2
    ];
  };

  # Non-root packet capture (Wireshark / Tshark / Termshark) & Smartcard/Crypto daemon
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };
  services.pcscd.enable = true;

  programs.appimage = {
    enable = true;
    binfmt = true; # Lets you run ./osu.AppImage or double-click any AppImage directly
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: [
        pkgs.icu
      ];
    };
  };

  # ----------------------------------------------------------------------------
  # 9. Additional System Services
  # ----------------------------------------------------------------------------
  virtualisation.docker.enable = true;
  services.udisks2.enable = true;
  services.upower.enable = true;
  programs.fish.enable = true;
  programs.zsh.enable = true;

  # Automatic updating
  system.autoUpgrade.enable = true;
  system.autoUpgrade.dates = "weekly";

  # Automatic cleanup
  nix.gc.automatic = true;
  nix.gc.dates = "daily";
  nix.gc.options = "--delete-older-than 10d";
  nix.settings.auto-optimise-store = true;

  # ----------------------------------------------------------------------------
  # 10. Fonts (Nerd Fonts, Terminus & Iosevka for Waybar, Kitty, Foot, st, dwm, chadwm)
  # ----------------------------------------------------------------------------
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.iosevka
    nerd-fonts.terminess-ttf
    nerd-fonts.symbols-only
    iosevka
    terminus_font
    terminus_font_ttf
    font-awesome
    noto-fonts
    noto-fonts-color-emoji
    symbola
    orbitron
  ];

  fonts.fontconfig.defaultFonts = {
    monospace = [ "JetBrainsMono Nerd Font" "Symbols Nerd Font Mono" "Noto Color Emoji" ];
    sansSerif = [ "JetBrainsMono Nerd Font" "Symbols Nerd Font" "Noto Color Emoji" ];
    serif = [ "JetBrainsMono Nerd Font" "Symbols Nerd Font" "Noto Color Emoji" ];
  };

  # ----------------------------------------------------------------------------
  # 11. NixOS System Release Version
  # ----------------------------------------------------------------------------
  system.stateVersion = "26.05";
}
