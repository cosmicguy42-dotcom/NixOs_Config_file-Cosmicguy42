let
  pkgs =
    if builtins.pathExists /etc/nixos/flake.lock then
      (builtins.getFlake "/etc/nixos").inputs.nixpkgs.legacyPackages.${builtins.currentSystem}
    else
      import <nixpkgs> { };
in
pkgs.mkShell {
  name = "st-dev";

  nativeBuildInputs = with pkgs; [
    gnumake
    pkg-config
    ncurses
  ];

  buildInputs = with pkgs; [
    libx11
    libxft
    fontconfig
    freetype
  ];

  shellHook = ''
    echo "st build shell ready — run: make clean && make install"
  '';
}
