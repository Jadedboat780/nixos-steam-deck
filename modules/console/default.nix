{
  config,
  lib,
  pkgs,
  local,
  ...
}:

let
  runtimeDir = "/run/user/${toString config.users.users.${local.username}.uid}";

  screenEnv = {
    SCREEN_LOG = "${runtimeDir}/deck-screen.log";
    TMUX_TMPDIR = runtimeDir;
  };

  bashOptions = [ ];

  screenFilter = pkgs.writeShellApplication {
    name = "screen-filter";
    inherit bashOptions;
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gnused
      pkgs.glibc.bin
    ];
    text = builtins.readFile ./screen-filter.sh;
  };

  screen = pkgs.writeShellApplication {
    name = "deck-screen";
    inherit bashOptions;
    runtimeInputs = [
      pkgs.tmux
      pkgs.fastfetch
      pkgs.ncurses
      pkgs.coreutils
      pkgs.gnugrep
    ];
    runtimeEnv = screenEnv;
    text = builtins.readFile ./deck-screen.sh;
  };

  sshCommand = pkgs.writeShellApplication {
    name = "ssh-command";
    inherit bashOptions;
    runtimeInputs = [ pkgs.tmux ];
    runtimeEnv = screenEnv // {
      SCREEN_FILTER = lib.getExe screenFilter;
    };
    text = builtins.readFile ./ssh-command.sh;
  };
in
{
  console = {
    packages = [ pkgs.terminus_font ];
    font = "ter-v28n";
    earlySetup = true;
    colors = [
      "000000"
      "e9653b"
      "39e9a8"
      "e5b684"
      "44aae6"
      "e17599"
      "3dd5e7"
      "cccccc"
      "598489"
      "e65029"
      "00ff9a"
      "e89440"
      "009afb"
      "ff578f"
      "5fffff"
      "d9fbff"
    ];
  };

  environment.etc."xdg/fastfetch/config.jsonc".source = ./fastfetch.jsonc;

  boot.kernelParams = [
    "quiet"
    "consoleblank=60"
  ];
  boot.consoleLogLevel = 3;

  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  systemd.services.deck-screen = {
    description = "fastfetch and SSH commands on the Deck screen";
    wantedBy = [ "multi-user.target" ];
    after = [
      "systemd-user-sessions.service"
      "multi-user.target"
    ];
    environment.TERM = "linux";
    serviceConfig = {
      User = local.username;
      ExecStart = lib.getExe screen;
      StandardInput = "tty";
      StandardOutput = "tty";
      TTYPath = "/dev/tty1";
      TTYReset = true;
      TTYVHangup = true;
      Restart = "always";
      RestartSec = 2;
    };
  };

  services.openssh.extraConfig = ''
    Match User ${local.username}
      ForceCommand ${lib.getExe sshCommand}
  '';

  programs.tmux = {
    enable = true;
    extraConfig = ''
      set -g window-size latest
      set -g mouse on
    '';
  };
}
