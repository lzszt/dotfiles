{ config, lib, ... }:

let
  cfg = config.modules.ssh;
in
{
  options.modules.ssh = {
    enable = lib.mkEnableOption "ssh";
    matchBlocks = lib.mkOption { default = { }; };
  };

  config = lib.mkIf cfg.enable {
    services.ssh-agent.enable = true;
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = cfg.matchBlocks // {
        "gitlab.active-group.de" = {
          HostKeyAlgorithms = "ssh-ed25519";
          KexAlgorithms = "sntrup761x25519-sha512@openssh.com";
        };
        "gitlab.com".HostKeyAlgorithms = "ssh-ed25519";
        "github.com".HostKeyAlgorithms = "ssh-ed25519";
      };
    };
  };
}
