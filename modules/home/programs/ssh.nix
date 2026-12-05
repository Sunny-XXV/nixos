{
  lib,
  meta,
  pkgs,
  ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  muxSettings = {
    ControlMaster = "auto";
    ControlPath = "~/.ssh/ctl-%C";
    ControlPersist = "10m";
  };
in
{
  services.ssh-agent = lib.mkIf (!isDarwin) {
    enable = true;
    defaultMaximumIdentityLifetime = 86400;
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = lib.optionals isDarwin [ "~/.orbstack/ssh/config" ];

    settings = {
      "*" = {
        AddKeysToAgent = "yes";
      }
      // lib.optionalAttrs isDarwin {
        UseKeychain = "yes";
      };

      "${meta.hosts.pc.name}" = muxSettings // {
        HostName = meta.hosts.pc.fqdn;
        Port = meta.hosts.pc.sshPort;
        User = meta.username;
        ForwardAgent = true;
      };

      "${meta.hosts.mac.name}" = muxSettings // {
        HostName = meta.hosts.mac.fqdn;
        Port = meta.hosts.mac.sshPort;
        User = meta.username;
      };

      "${meta.hosts.arch.name}" = muxSettings // {
        HostName = meta.hosts.arch.fqdn;
        Port = meta.hosts.arch.sshPort;
        User = meta.username;
        ForwardAgent = true;
      };

      "cc-pc" = {
        HostName = "lenovo4090.tail8971c6.ts.net";
        Port = 2222;
        User = "ydsunyan123";
        SetEnv.TERM = "xterm-256color";
      };

      "github.com" = muxSettings // {
        AddKeysToAgent = "yes";
        HostName = "github.com";
        User = "git";
        IdentityFile = [ "~/.ssh/id_ed25519" ];
        IdentitiesOnly = true;
      };
    };
  };
}
