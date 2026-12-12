{ pkgs, local, ... }:

{
  users.users.${local.username} = {
    isNormalUser = true;
    uid = 1000;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    autoSubUidGidRange = true;
    linger = true;
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = local.sshKeys;
  };

  programs.fish.enable = true;

  assertions = [
    {
      assertion = local.sshKeys != [ ];
      message = "Add your SSH public key to sshKeys in local.nix";
    }
  ];
}
