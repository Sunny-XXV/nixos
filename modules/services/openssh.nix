{
  lib,
  meta,
  options,
  ...
}:
let
  isDarwin = options ? launchd;
  isLinux = options ? systemd;

  commonSettings = {
    PermitRootLogin = "no";
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
    ClientAliveInterval = 60;
    ClientAliveCountMax = 5;
  };

  formatValue = v: if builtins.isBool v then if v then "yes" else "no" else toString v;
  renderSshdConfig = attrs: lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k} ${formatValue v}") attrs);
in
{
  config = lib.mkMerge [
    {
      services.openssh.enable = true;
      users.users.${meta.username}.openssh.authorizedKeys.keys = meta.sshKeys;
    }

    (lib.optionalAttrs isLinux {
      services.openssh = {
        settings = commonSettings // {
          X11Forwarding = true;
          UsePAM = true;
        };
        openFirewall = true;
        ports = [ meta.hosts.pc.sshPort ];
        extraConfig = ''
          Match Address 100.64.0.0/10
            PermitRootLogin prohibit-password
        '';
      };

      users.users.root.openssh.authorizedKeys.keys = meta.sshKeys;

      systemd.services.sshd.serviceConfig = {
        CPUWeight = 1000;
        IOWeight = 1000;
        MemoryMin = "50M";
        OOMScoreAdjust = -1000;

        Restart = "always";
        RestartSec = "5s";
      };

      programs.mosh = {
        enable = true;
        openFirewall = true;
      };
    })

    (lib.optionalAttrs isDarwin {
      services.openssh.extraConfig = renderSshdConfig commonSettings;
    })
  ];
}
