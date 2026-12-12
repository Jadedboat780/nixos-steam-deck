{ ... }:

{
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 3;
    editor = false;
  };
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.timeout = 3;
}
