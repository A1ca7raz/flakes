{ ... }:
{
  wayland.windowManager.niri.settings.binds = {
    "Print".screenshot = [];

    "Ctrl+Print".screenshot-screen = [];

    "Alt+Print".screenshot-window = [];
  };

  wayland.windowManager.niri.settings.screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
}
