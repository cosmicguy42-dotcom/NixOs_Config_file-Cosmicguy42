let
  pkgs =
    if builtins.pathExists /etc/nixos/flake.lock then
      (builtins.getFlake "/etc/nixos").inputs.nixpkgs.legacyPackages.${builtins.currentSystem}
    else
      import <nixpkgs> { };
in
pkgs.mkShell {
  name = "dwm-dev";

  nativeBuildInputs = with pkgs; [
    gnumake
    pkg-config
  ];

  buildInputs = with pkgs; [
    libx11
    libxinerama
    libxft
    fontconfig
    freetype
  ];

  shellHook = ''
    echo "dwm build shell ready — run: make clean && make install"
  '';
}
