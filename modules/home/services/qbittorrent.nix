{
  config,
  lib,
  pkgs,
  ...
}:
let
  homeDir = config.home.homeDirectory;
  configDir = "${homeDir}/.config/qBittorrent";
  dataDir = "${homeDir}/Library/Application Support/qBittorrent";
  logFile = "${homeDir}/Library/Logs/qbittorrent.log";

  configFile = pkgs.writeText "qBittorrent.ini" ''
    [Application]
    FileLogger\Age=1
    FileLogger\AgeType=1
    FileLogger\Backup=true
    FileLogger\DeleteOld=true
    FileLogger\Enabled=true
    FileLogger\MaxSizeBytes=66560
    FileLogger\Path=${dataDir}/logs

    [BitTorrent]
    Session\AddExtensionToIncompleteFiles=true
    Session\AddTorrentStopped=false
    Session\AddTrackersEnabled=false
    Session\AddTrackersFromURLEnabled=true
    Session\AdditionalTrackersURL=https://raw.githubusercontent.com/XIU2/TrackersListCollection/master/best.txt
    Session\AnnounceToAllTrackers=true
    Session\DefaultSavePath=${homeDir}/Downloads
    Session\GlobalMaxRatio=2.5
    Session\Port=46683
    Session\QueueingSystemEnabled=false
    Session\SSL\Port=35128

    [Core]
    AutoDeleteAddedTorrentFile=Never

    [LegalNotice]
    Accepted=true

    [Meta]
    MigrationVersion=12

    [Preferences]
    Advanced\updateCheck=false
    General\DeleteTorrentsFilesAsDefault=true
    General\Locale=en

    [WebUI]
    Address=*
    AuthSubnetWhitelist=100.64.0.0/10, fd7a:115c:a1e0::/48
    AuthSubnetWhitelistEnabled=true
    CSRFProtection=true
    HostHeaderValidation=true
    LocalHostAuth=false
    Port=9617
    ServerDomains=*
    UseUPnP=false
  '';

  startScript = pkgs.writeShellScript "qbittorrent-nox-darwin" ''
    set -euo pipefail
    ${pkgs.coreutils}/bin/mkdir -p "${configDir}" "${dataDir}/logs"
    ${pkgs.coreutils}/bin/install -m 600 "${configFile}" "${configDir}/qBittorrent.ini"
    exec ${lib.getExe pkgs.qbittorrent-nox} --confirm-legal-notice
  '';
in
{
  home.packages = [ pkgs.qbittorrent-nox ];

  launchd.agents.qbittorrent = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    restartTriggers = [ configFile ];
    config = {
      Label = "org.nix-community.home.qbittorrent";
      ProgramArguments = [ "${startScript}" ];
      EnvironmentVariables = {
        LANG = "en_US.UTF-8";
        LC_ALL = "en_US.UTF-8";
      };
      RunAtLoad = false;
      KeepAlive = false;
      ProcessType = "Background";
      LimitLoadToSessionType = "Aqua";
      StandardOutPath = logFile;
      StandardErrorPath = logFile;
    };
  };
}
