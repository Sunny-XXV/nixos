{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex.enable = true;
  services.rex.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
}
