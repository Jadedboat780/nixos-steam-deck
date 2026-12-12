{
  lib,
  modulesPath,
  local,
  ...
}:

let
  ssid = builtins.getEnv "WIFI_SSID";
  psk = builtins.getEnv "WIFI_PSK";
in
{
  imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];

  users.users.nixos.openssh.authorizedKeys.keys = local.sshKeys;

  hardware.enableRedistributableFirmware = true;

  networking.networkmanager.ensureProfiles.profiles = lib.optionalAttrs (ssid != "") {
    home = import ../../modules/wifi-profile.nix { inherit ssid psk; };
  };

  assertions = [
    {
      assertion = local.sshKeys != [ ];
      message = "Add your SSH public key to sshKeys in local.nix";
    }
  ];

  system.stateVersion = "26.05";
}
