{
  config,
  pkgs,
  ...
}: let
  constants = import ../_shared_configs/constants.nix;

  bryggjaktBackupScript = pkgs.writeScript "bryggjakt-backup" ''
    #!${pkgs.stdenv.shell}
    ${builtins.readFile ./scripts/bryggjakt-backup.sh}
  '';
in {
  imports = [
    ./hardware-configuration.nix
    ./caddy.nix
  ];

  sops = {
    defaultSopsFile = ./secrets.yaml;
    age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];

    secrets = {
      bryggjakt_s3_access_key_id = {};
      bryggjakt_s3_secret_access_key = {};
    };

    templates."bryggjakt-backup.env".content = ''
      RCLONE_CONFIG_S3_ACCESS_KEY_ID=${config.sops.placeholder.bryggjakt_s3_access_key_id}
      RCLONE_CONFIG_S3_SECRET_ACCESS_KEY=${config.sops.placeholder.bryggjakt_s3_secret_access_key}
    '';
  };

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
    ctop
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

  systemd.services.bryggjakt-backup = {
    description = "Backup bryggjakt (Postgres + project) to S3";
    after = ["network-online.target" "docker.service"];
    wants = ["network-online.target"];
    requires = ["docker.service"];
    path = [pkgs.rclone pkgs.gnutar pkgs.gzip pkgs.docker];
    serviceConfig = {
      Type = "oneshot";
      User = "root";
      EnvironmentFile = config.sops.templates."bryggjakt-backup.env".path;
      ExecStart = "${bryggjaktBackupScript}";
    };
  };

  systemd.timers.bryggjakt-backup = {
    description = "Daily backup of bryggjakt to S3";
    wantedBy = ["timers.target"];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "15min";
    };
  };

  system.stateVersion = "26.11"; # Did you read the comment?
}
