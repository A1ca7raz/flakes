{ ... }:
{
  wayland.windowManager.niri.settings.binds = {
    "Mod+O" = {
      _props.repeat = false;
      toggle-overview = [];
    };

    "Mod+P" = {
      _props.cooldown-ms = 300;
      power-off-monitors = [];
    };

    "Mod+Shift+Slash".show-hotkey-overlay = [];

    "Mod+Alt+L" = {
      _props.hotkey-overlay-title = "Lock Screen";
      spawn-sh = "loginctl lock-session";
    };
  };
}
