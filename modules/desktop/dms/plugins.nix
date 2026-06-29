{ home, pkgs, ... }:
{
  programs.dank-material-shell.plugins = {
    dankHooks.enable = true;
    dankKDEConnect.enable = true;
  };
}
