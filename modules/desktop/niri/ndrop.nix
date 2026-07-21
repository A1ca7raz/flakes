{ home, pkgs, ... }:
{
  home.packages = [ pkgs.ndrop ];

  wayland.windowManager.niri.settings = {
    workspace = [ "ndrop" ];
    binds."F1".spawn = [ "ndrop" "alacritty" "--class" "alacritty_dropdown" ];

    window-rule = [
      {
        match._props.app-id = "^alacritty_dropdown$";
        open-floating = true;
        default-column-width.proportion = .8;
        default-window-height.proportion = .55;
        default-floating-position._props = {
          x = 0;
          y = 2;
          relative-to = "top";
        };
      }
    ];
  };
}
