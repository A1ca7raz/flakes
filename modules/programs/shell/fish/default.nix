{ lib, user, ... }:
let
  inherit (lib) ls;
in {
  programs.fish = {
    enable = true;
    useBabelfish = true;

    interactiveShellInit = ''
      set -U fish_greeting
    '';
  };

  environment.persistence."/nix/persist" = {
    directories = [ "/root/${ls "fish"}" ];
    users =
      if user != "root"
      then {
        "${user}".directories = [ (ls "fish") ];
      }
      else {};
  };
}
