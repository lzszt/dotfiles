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

      matchBlocks = cfg.matchBlocks // {
        "gitlab.active-group.de".extraOptions = {
          HostKeyAlgorithms = "ssh-ed25519";
          KexAlgorithms = "sntrup761x25519-sha512@openssh.com";
        };
        "gitlab.com".extraOptions."HostKeyAlgorithms" = "ssh-ed25519";
        "github.com".extraOptions."HostKeyAlgorithms" = "ssh-ed25519";
        "*" = {
          forwardAgent = false;
          addKeysToAgent = "yes";
          compression = false;
          serverAliveInterval = 0;
          serverAliveCountMax = 3;
          hashKnownHosts = false;
          userKnownHostsFile = "~/.ssh/known_hosts";
          controlMaster = "no";
          controlPath = "~/.ssh/master-%r@%n:%p";
          controlPersist = "no";
        };
      };
    };
  };
}
