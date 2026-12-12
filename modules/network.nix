{ ... }:

{
  networking.networkmanager = {
    enable = true;
    wifi.powersave = false;
  };

  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
  };

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
    };
  };
}
