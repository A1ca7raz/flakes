{ home, ... }:
{
  programs.alacritty = {
    enable = true;

    theme = "breeze";

    settings = {
      window.opacity = 0;
      font = {
        size = 12;
        normal.family = "CaskaydiaCove Nerd Font Mono";
      };
    };
  };
}
