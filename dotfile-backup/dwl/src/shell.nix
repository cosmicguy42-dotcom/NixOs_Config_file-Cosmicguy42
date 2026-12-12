let
  pkgs =
    if builtins.pathExists /etc/nixos/flake.lock then
      (builtins.getFlake "/etc/nixos").inputs.nixpkgs.legacyPackages.${builtins.currentSystem}
    else
      import <nixpkgs> { };
in
pkgs.mkShell {
  name = "dwl-dev";

  nativeBuildInputs = with pkgs; [
    gnumake
    pkg-config
    wayland-scanner
  ];

  buildInputs = with pkgs; [
    wayland
    wayland-protocols
    wlroots_0_20
    libxkbcommon
    libinput
    pixman
    libdrm
  ];

  shellHook = ''
    echo "dwl build shell ready — run: make clean && make install"
  '';
}
