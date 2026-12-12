{ local, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/boot.nix
    ../../modules/hardware.nix
    ../../modules/power.nix
    ../../modules/network.nix
    ../../modules/wifi.nix
    ../../modules/ssh.nix
    ../../modules/console.nix
    ../../modules/podman.nix
    ../../modules/vaultwarden.nix
    ../../modules/users.nix
    ../../modules/base.nix
  ];

  networking.hostName = "deck";
  time.timeZone = local.timeZone;
  i18n.defaultLocale = "en_US.UTF-8";

  system.stateVersion = "26.11";
}
