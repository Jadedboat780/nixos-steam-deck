{
  inputs.steamdeck.url = "github:Jadedboat780/nixos-steam-deck";

  outputs =
    { steamdeck, ... }:
    let
      local = import ./local.nix;
    in
    {
      nixosConfigurations = {
        deck = steamdeck.lib.mkDeck { inherit local; };
        installer = steamdeck.lib.mkInstaller { inherit local; };
      };
    };
}
