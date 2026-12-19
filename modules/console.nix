{
  config,
  pkgs,
  local,
  ...
}:

let
  runtimeDir = "/run/user/${toString config.users.users.${local.username}.uid}";
  log = "${runtimeDir}/deck-screen.log";

  screen = pkgs.writeShellScript "deck-screen" ''
    sig() { stat -c '%y %s' ${log} 2>/dev/null; }
    age() { echo $(( $(date +%s) - $(stat -c %Y ${log} 2>/dev/null || echo 0) )); }
    shown=""
    skip=""
    while true; do
      session="$(tmux ls -F '#{session_name}' 2>/dev/null | grep -m1 '^cmd-')"
      if [ -n "$session" ]; then
        printf '\033[13]\033[9;0]'
        tmux attach-session -r -t "$session"
        sleep 0.5
        shown=""
        skip="$(sig)"
        continue
      fi
      if [ "$(age)" -lt 60 ] && [ "$(sig)" != "$skip" ]; then
        if [ "$(sig)" != "$shown" ]; then
          shown="$(sig)"
          printf '\033[13]\033[9;0]'
          clear
          tail -n "$(( $(tput lines) - 1 ))" ${log}
        fi
        sleep 1
        continue
      fi
      printf '\033[9;1]'
      clear
      fastfetch
      idle="$(sig)"
      until tmux ls -F '#{session_name}' 2>/dev/null | grep -q '^cmd-' || [ "$(sig)" != "$idle" ]; do
        sleep 1
      done
      shown=""
    done
  '';

  sshCommand = pkgs.writeShellScript "ssh-command" ''
    cmd="''${SSH_ORIGINAL_COMMAND-}"
    export TMUX_TMPDIR=${runtimeDir}
    if [ -z "$cmd" ]; then
      exec "$SHELL" -l
    fi
    case "$cmd" in
      "rsync --server"* | "scp "* | *sftp-server* | internal-sftp* | git-upload-pack* | git-receive-pack* | *"nix-store --serve"* | *"nix-daemon --stdio"*)
        exec "$SHELL" -c "$cmd"
        ;;
    esac
    printf '$ %s\n' "$cmd" > ${log}
    if [ -t 0 ] && [ -t 1 ]; then
      exec ${pkgs.tmux}/bin/tmux new-session -s "cmd-$$" -- ${pkgs.bash}/bin/bash -c '
        "$SHELL" -c "$1"
        rc=$?
        if [ "$rc" -ne 0 ]; then
          printf "\n[exit code %s] Press Enter to close\n" "$rc"
          read -r _
        fi
      ' _ "$cmd"
    fi
    clean() {
      head -c 65536 \
        | stdbuf -oL ${pkgs.glibc.bin}/bin/iconv -c -f UTF-8 -t UTF-8 \
        | LC_ALL=C ${pkgs.gnused}/bin/sed -u -E 's/\x1b\[[0-9;?]*[A-Za-z]//g; s/[[:cntrl:]]//g' >> ${log}
    }
    exec > >(tee -p >(clean)) 2> >(tee -p >(clean) >&2)
    exec "$SHELL" -c "$cmd"
  '';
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

  boot.kernelParams = [ "quiet" ];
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
    path = [
      pkgs.tmux
      pkgs.fastfetch
      pkgs.ncurses
      pkgs.coreutils
      pkgs.gnugrep
    ];
    environment = {
      TERM = "linux";
      TMUX_TMPDIR = runtimeDir;
    };
    serviceConfig = {
      User = local.username;
      ExecStart = screen;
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
      ForceCommand ${sshCommand}
  '';

  programs.tmux = {
    enable = true;
    extraConfig = ''
      set -g window-size latest
      set -g mouse on
    '';
  };
}
