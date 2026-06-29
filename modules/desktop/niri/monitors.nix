{ home, ... }:
{
  wayland.windowManager.niri.settings.output = [
    {
      _args = [ "eDP-1" ];
      scale = 1;
    }
  ];
}
