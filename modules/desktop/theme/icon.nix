{ home, pkgs, ... }:
{
  gtk = {
    enable = true;
    iconTheme = {
      name = "Tela-blue";
      package = pkgs.tela-icon-theme;
    };
  };
}
