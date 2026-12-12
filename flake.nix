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
    {
      self,
      nixpkgs,
      jovian,
      ...
    }:
    {
      lib = {
        mkDeck =
          {
            local,
            modules ? [ ],
          }:
          nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = { inherit local; };
            modules = [
              jovian.nixosModules.default
              ./hosts/deck/configuration.nix
            ]
            ++ modules;
          };

        mkInstaller =
          {
            local,
            modules ? [ ],
          }:
          nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = { inherit local; };
            modules = [ ./hosts/installer/configuration.nix ] ++ modules;
          };
      };

      nixosConfigurations = {
        deck = self.lib.mkDeck { local = import ./local.nix; };
        installer = self.lib.mkInstaller { local = import ./local.nix; };
      };

      templates.default = {
        path = ./template;
        description = "Private flake with your own local.nix on top of steamdeck-nixos";
      };
    };
}
