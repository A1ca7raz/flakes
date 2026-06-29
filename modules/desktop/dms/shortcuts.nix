{ home, ... }:
{
  wayland.windowManager.niri.settings.binds = {
    "Mod+R" = {
      _props.hotkey-overlay-title = "Open Launcher (DMS)";
      spawn = [ "dms" "ipc" "call" "spotlight" "toggle" ];
    };

    "Mod+S" = {
      _props.hotkey-overlay-title = "Open Settings (DMS)";
      spawn = [ "dms" "ipc" "call" "settings" "toggle" ];
    };

    "Mod+Alt+L" = {
      _props.hotkey-overlay-title = "Lock Screen (DMS)";
      spawn = [ "dms" "ipc" "call" "lock" "lock" ];
    };
  };
}
