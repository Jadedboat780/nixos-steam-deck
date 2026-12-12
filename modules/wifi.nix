{ ... }:

{
  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ "/var/lib/secrets/wifi.env" ];
    profiles.home = import ./wifi-profile.nix {
      ssid = "$WIFI_SSID";
      psk = "$WIFI_PSK";
    };
  };
}
