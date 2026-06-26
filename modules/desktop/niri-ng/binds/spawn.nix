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

    "Mod+R" = {
      _props.hotkey-overlay-title = "Open Launcher (Noctalia)";
      spawn = [ "noctalia-shell" "ipc" "call" "launcher" "toggle" ];
    };

    "Mod+S" = {
      _props.hotkey-overlay-title = "Open Settings (Noctalia)";
      spawn = [ "noctalia-shell" "ipc" "call" "settings" "toggle" ];
    };

    "Mod+Alt+L" = {
      _props.hotkey-overlay-title = "Lock Screen (Noctalia)";
      spawn = [ "noctalia-shell" "ipc" "call" "lockScreen" "lock" ];
    };
  };
}
