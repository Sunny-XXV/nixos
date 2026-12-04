{
  config,
  lib,
  pkgs,
  ...
}:
let
  homeDir = config.home.homeDirectory;
  runtimeDir = "${homeDir}/Library/Application Support/espanso";
  logFile = "${homeDir}/Library/Logs/espanso.log";
  espansoBin = "/Applications/Espanso.app/Contents/MacOS/espanso";
in
{
  dotfiles.links = {
    ".config/espanso/config/default.yml" = "espanso/config/default.yml";
    ".config/espanso/match/base.yml" = "espanso/match/base.yml";
  };

  home.sessionVariables = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    ESPANSO_RUNTIME_DIR = runtimeDir;
  };

  launchd.agents.espanso = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    config = {
      Label = "org.nix-community.home.espanso";
      ProgramArguments = [
        espansoBin
        "daemon"
      ];
      EnvironmentVariables = {
        LANG = "en_US.UTF-8";
        LC_ALL = "en_US.UTF-8";
        ESPANSO_RUNTIME_DIR = runtimeDir;
        PATH = "${homeDir}/.nix-profile/bin:/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      };
      RunAtLoad = true;
      KeepAlive = true;
      ProcessType = "Interactive";
      LimitLoadToSessionType = "Aqua";
      ThrottleInterval = 5;
      StandardOutPath = logFile;
      StandardErrorPath = logFile;
    };
  };
}
