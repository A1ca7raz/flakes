# https://docs.noctalia.dev/noctalia/v5.6.0/compositor-settings/niri/
{ ... }:
{
  wayland.windowManager.niri.settings = {
    window-rule = [
      # Floating Noctalia settings window.
      {
        match._props.app-id = "dev.noctalia.Noctalia";
        open-floating = true;
        default-column-width.fixed = 1080;
        default-window-height.fixed = 920;
      }
    ];

    layer-rule = [
      # Stationary wallpaper (docs option 2): place the regular wallpaper
      # on the backdrop so it does not scroll when switching workspaces.
      {
        match._props.namespace = "^noctalia-wallpaper";
        place-within-backdrop = true;
      }

      # Noctalia bar, panels, dock, notifications and OSD: no xray.
      {
        match._props.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$";
        background-effect.xray = false;
      }

      # Window switcher: blur without xray.
      {
        match._props.namespace = "noctalia-window-switcher";
        background-effect = {
          blur = true;
          xray = false;
        };
      }
    ];

    # Stationary wallpaper (docs option 2): transparent workspace background
    # so the backdrop stays visible at all times.
    layout.background-color = "transparent";

    # Optionally disable workspace shadows in the overview (docs option 2).
    # overview.workspace-shadow.off = [];

    binds = {
      # Core Noctalia binds.
      "Mod+R" = {
        _props.hotkey-overlay-title = "Open Launcher (Noctalia)";
        spawn-sh = "noctalia msg panel-toggle launcher";
      };
      "Mod+S" = {
        _props.hotkey-overlay-title = "Open Settings (Noctalia)";
        spawn-sh = "noctalia msg settings-toggle";
      };
      "Alt+Tab".spawn-sh = "noctalia msg window-switcher hold";
      "Alt+Shift+Tab".spawn-sh = "noctalia msg window-switcher hold reverse";
    };
  };
}
