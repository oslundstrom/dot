{
  description = "NixOS configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      mkHost = name: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          home-manager.nixosModules.home-manager
          ./nixos/common.nix
          ./nixos/hosts/${name}
        ];
      };
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in {
      # Rebuild wallpaper/roman-*.jpg: nix run .#roman-wallpapers
      apps.x86_64-linux.roman-wallpapers = {
        type = "app";
        meta.description = "Build labelled Roman Space Telescope wallpapers";
        program = "${pkgs.writeShellScript "roman-wallpapers" ''
          export FONT=${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSans.ttf
          exec ${pkgs.python3.withPackages (p: [ p.pillow ])}/bin/python3 -I \
            ${./scripts/roman-wallpapers.py} "$@"
        ''}";
      };

      # One entry per directory in nixos/hosts
      nixosConfigurations = nixpkgs.lib.genAttrs
        (builtins.attrNames (builtins.readDir ./nixos/hosts))
        mkHost;
    };
}
