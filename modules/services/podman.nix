{ lib, pkgs, ... }:

{
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  virtualisation.containers.containersConf.settings.containers.log_driver = "journald";

  systemd.sockets.podman.wantedBy = lib.mkForce [ ];
  systemd.user.sockets.podman.wantedBy = [ "sockets.target" ];
  systemd.user.timers.podman-auto-update.wantedBy = [ "timers.target" ];

  systemd.user.services.podman-prune = {
    description = "Remove unused Podman images and containers";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.podman}/bin/podman system prune --all --force";
    };
  };
  systemd.user.timers.podman-prune = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };

  environment.variables.DOCKER_HOST = "unix://\${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/podman/podman.sock";

  environment.systemPackages = [ pkgs.docker-compose ];
}
