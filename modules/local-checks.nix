{ local, ... }:

{
  assertions = [
    {
      assertion = local.sshKeys != [ ];
      message = "Add your SSH public key to sshKeys in local.nix";
    }
  ];
}
