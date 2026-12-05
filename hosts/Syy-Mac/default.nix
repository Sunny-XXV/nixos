{
  inputs,
  meta,
  pkgs,
  ...
}:
{
  imports = [
    inputs.nix-homebrew.darwinModules.nix-homebrew
    inputs.home-manager.darwinModules.home-manager
    inputs.sops-nix.darwinModules.sops

    ../../modules/system/nix.nix
    ../../modules/system/basic.nix
    ../../modules/system/darwin-pref.nix
    ../../modules/system/darwin-debloat.nix
    ../../modules/security/sops.nix
    ../../modules/desktop/homebrew.nix
    ../../modules/desktop/darwin-apps.nix
    ../../modules/desktop/fonts.nix
    # ../../modules/services/llama.nix
    ../../modules/services/openssh.nix
    ../../modules/services/sleep-bt.nix
    ../../modules/services/tailscale.nix
    ../../modules/services/mihomo.nix
  ];

  networking = {
    hostName = "Syy-Mac";
    computerName = "Syy-Mac";
    localHostName = "Syy-Mac";
  };
  nixpkgs.hostPlatform = "aarch64-darwin";

  system = {
    primaryUser = meta.username;
    stateVersion = 6;
    configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  };

  environment.shells = [ pkgs.bashInteractive ];
  programs.zsh.enable = false;

  users.users.${meta.username}.home = "/Users/${meta.username}";
  home-manager = {
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs meta; };
    useGlobalPkgs = true;
    useUserPackages = true;
    users.${meta.username} = {
      imports = [
        ../../modules/home/environment.nix
        ../../modules/home/dotfiles
        ../../modules/home/packages/general.nix
        ../../modules/home/packages/media.nix
        ../../modules/home/programs/btop.nix
        ../../modules/home/programs/claudecode.nix
        ../../modules/home/programs/codex.nix
        ../../modules/home/programs/direnv.nix
        ../../modules/home/programs/eza.nix
        ../../modules/home/programs/fastfetch.nix
        ../../modules/home/programs/fish
        ../../modules/home/programs/fzf.nix
        ../../modules/home/programs/git.nix
        ../../modules/home/programs/rbw.nix
        ../../modules/home/programs/man.nix
        ../../modules/home/programs/nvim
        ../../modules/home/programs/pi-agent.nix
        ../../modules/home/programs/skills.nix
        ../../modules/home/programs/ssh.nix
        ../../modules/home/programs/tmux.nix
        ../../modules/home/programs/vscodium.nix
        ../../modules/home/programs/yazi.nix
        ../../modules/home/programs/zed.nix
        ../../modules/home/programs/zoxide.nix
        ../../modules/home/desktop/karabiner.nix
        ../../modules/home/desktop/rime.nix
        ../../modules/home/services/asr-ptt
        ../../modules/home/services/espanso.nix
        ../../modules/home/services/qbittorrent.nix
        ../../modules/home/services/rex.nix
      ];
    };
  };
}
