{ ssid, psk }:

{
  connection = {
    id = "home";
    type = "wifi";
    autoconnect = "true";
  };
  wifi = {
    inherit ssid;
    mode = "infrastructure";
  };
  wifi-security = {
    key-mgmt = "wpa-psk";
    inherit psk;
  };
  ipv4.method = "auto";
  ipv6.method = "auto";
}
