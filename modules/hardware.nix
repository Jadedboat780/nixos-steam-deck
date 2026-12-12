{ ... }:

{
  jovian.devices.steamdeck = {
    enable = true;
    enableOsFanControl = false;
    enableSoundSupport = false;
    enableVendorDrivers = false;
    enableXorgRotation = false;
    enableControllerUdevRules = false;
    enablePerfControlUdevRules = false;
    enableFwupdBiosUpdates = false;
  };
  jovian.steam.enable = false;

  nixpkgs.config.allowUnfree = true;

  hardware.enableRedistributableFirmware = true;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };
}
