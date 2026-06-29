{ ... }:
{
  wayland.windowManager.niri.settings.binds = {
    "Mod+C" = {
      _props.hotkey-overlay-title = "Open Browser: Chromium";
      spawn = [ "chromium" ];
    };

    "Mod+T" = {
      _props.hotkey-overlay-title = "Open Terminal: Alacritty";
      spawn = [ "alacritty" ];
    };
  };
}
