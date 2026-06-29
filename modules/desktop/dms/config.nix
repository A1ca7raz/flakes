{ home, ... }:
let
  inherit (builtins)
    readFile
    fromJSON
  ;
in {
  programs.dank-material-shell.settings = fromJSON (readFile ./config/settings.json);
}
