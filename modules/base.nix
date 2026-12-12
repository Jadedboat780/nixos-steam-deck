{ pkgs, local, ... }:

{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    trusted-users = [
      "root"
      "@wheel"
    ];
  };

  programs.nh = {
    enable = true;
    flake = local.flakePath or "/home/${local.username}/steamdeck-nixos";
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep 3";
    };
  };

  services.journald.settings.Journal.SystemMaxUse = "500M";

  environment.defaultPackages = [ ];

  services.earlyoom.enable = true;

  programs.bandwhich.enable = true;

  programs.git.enable = true;
  programs.starship.enable = true;

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.fish.shellAliases = {
    ls = "eza --group-directories-first";
    ll = "eza -lah --group-directories-first --git";
    tree = "eza --tree";
    cat = "bat --paging=never";
  };

  environment.systemPackages = with pkgs; [
    vim
    curl
    ripgrep
    fd
    jaq
    lm_sensors
    pciutils
    usbutils
    eza
    bat
    bottom
    dust
    procs
    fastfetch
    rsync
    trippy
    lsof
    rustic
  ];
}
