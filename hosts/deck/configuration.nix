{ local, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/local-checks.nix
    ../../modules/boot.nix
    ../../modules/hardware.nix
    ../../modules/power.nix
    ../../modules/network.nix
    ../../modules/wifi
    ../../modules/ssh.nix
    ../../modules/console
    ../../modules/users.nix
    ../../modules/base.nix
    ../../modules/services/podman.nix
    ../../modules/services/vaultwarden.nix
  ];

  networking.hostName = "deck";
  time.timeZone = local.timeZone;
  i18n.defaultLocale = "en_US.UTF-8";

  system.stateVersion = "26.11";
}
