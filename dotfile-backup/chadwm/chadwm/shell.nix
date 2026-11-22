let
  pkgs =
    if builtins.pathExists /etc/nixos/flake.lock then
      (builtins.getFlake "/etc/nixos").inputs.nixpkgs.legacyPackages.${builtins.currentSystem}
    else
      import <nixpkgs> { };
in
pkgs.mkShell {
  name = "chadwm-dev";

  nativeBuildInputs = with pkgs; [
    gnumake
    pkg-config
  ];

  buildInputs = with pkgs; [
    libx11
    libxinerama
    libxft
    libxrender
    imlib2
    fontconfig
    freetype
  ];

  shellHook = ''
    echo "chadwm build shell ready — run: make clean && make install"
  '';
}
