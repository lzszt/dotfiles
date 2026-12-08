{
  self,
  pkgs,
  lib,
  custom,
  inputs,
  ...
}:
{
  boot = {
    tmp.cleanOnBoot = true;
    # Use the systemd-boot EFI boot loader.
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_latest;
  };

  networking = {
    hostName = custom.hostname;
    networkmanager.enable = true;
    firewall.enable = true;
  };

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  i18n = {
    supportedLocales = [
      "de_DE.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
    ];

    defaultLocale = "en_US.UTF-8";
  };

  services.riemann-tools = {
    enableHealth = true;
    riemannHost = "monitoring.lzszt.info";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users = lib.mapAttrs (user: _: {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "dialout"
    ];
    shell = pkgs.fish;
  }) custom.users;

  programs = {
    ssh = {
      hostKeyAlgorithms = [ "ssh-mldsa44-ed25519" ];
      kexAlgorithms = [ "mlkem768x25519-sha256" ];
      extraConfig = "RequiredRSASize 3072";
    };
    fish.enable = true;
  };

  environment.systemPackages = [
    pkgs.nixfmt
    inputs.zig-utils.packages.${pkgs.stdenv.hostPlatform.system}.nixwhich
  ];

  nix = {
    package = pkgs.nixVersions.latest;
    settings = {
      trusted-users = [ "root" ] ++ lib.attrNames custom.users;
      trusted-public-keys = [ "turing:2Om1SNna/w1LfgW+hIy/A7LAQOLLewfQTSHZ5FL8j/k=" ];
    };
  };

  system.configurationRevision = self.rev or "dirty";
}
