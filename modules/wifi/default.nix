{ ... }:

{
  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ "/var/lib/secrets/wifi.env" ];
    profiles.home = import ./profile.nix {
      ssid = "$WIFI_SSID";
      psk = "$WIFI_PSK";
    };
  };
}
