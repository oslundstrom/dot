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
    in {
      # One entry per directory in nixos/hosts
      nixosConfigurations = nixpkgs.lib.genAttrs
        (builtins.attrNames (builtins.readDir ./nixos/hosts))
        mkHost;
    };
}
