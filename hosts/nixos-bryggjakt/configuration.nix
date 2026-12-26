{
  config,
  pkgs,
  ...
}: let
  constants = import ../_shared_configs/constants.nix;
in {
  imports = [
    ./hardware-configuration.nix
    ./caddy.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos-bryggjakt";
  networking.networkmanager.enable = true;

  networking.firewall.allowedTCPPorts = [
    22228
    80
    443
  ];

  services.openssh = {
    enable = true;
    ports = [22228];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  time.timeZone = "Europe/Stockholm";
  i18n.defaultLocale = "en_SE.UTF-8";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [
    "root"
    "emil"
  ];

  services.journald.settings.Journal = {
    SystemMaxUse = "300M";
    SystemMaxFileSize = "40M";
    MaxRetentionSec = "4day";
  };

  environment.systemPackages = with pkgs; [
    jq
    git
    caddy
    goaccess
    screen
    docker-compose
    direnv
    rclone
  ];

  services.xserver.xkb = {
    layout = "se";
    variant = "";
  };

  console.keyMap = "sv-latin1";

  users.users."emil" = {
    isNormalUser = true;
    description = "emil";
    packages = with pkgs; [];
    openssh.authorizedKeys.keys = [constants.emilSshKey];
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
  };

  virtualisation.docker.enable = true;

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11"; # Did you read the comment?
}
