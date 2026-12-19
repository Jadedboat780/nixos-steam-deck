{
  description = "Steam Deck home server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, jovian, ... }:
    let
      local = import ./local.nix;
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

      nixosConfigurations = {
        deck = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit local; };
          modules = [
            jovian.nixosModules.default
            ./hosts/deck/configuration.nix
          ];
        };

        installer = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit local; };
          modules = [ ./hosts/installer/configuration.nix ];
        };
      };
    };
}
