{ home, self, ... }:
let
  inherit (builtins)
    concatStringsSep
    map
  ;

  niriConfigFiles = [
    "alttab"
    "binds"
    "colors"
    "cursor"
    # "layout"
    "outputs"
    "windowrules"
    "wpblur"
  ];
in {
  imports = [
    self.homeModules.dms
  ];

  programs.dank-material-shell = {
    enable = true;

    systemd = {
      enable = true;             # Systemd service for auto-start
      restartIfChanged = true;   # Auto-restart dms.service when dank-material-shell changes
    };

    # Core features
    enableSystemMonitoring = true;     # System monitoring widgets (dgop)
    enableVPN = true;                  # VPN management widget
    enableDynamicTheming = true;       # Wallpaper-based theming (matugen)
    enableAudioWavelength = true;      # Audio visualizer (cava)
    enableCalendarEvents = true;       # Calendar integration (khal)
    enableClipboardPaste = true;       # Pasting items from the clipboard (wtype)
  };

  wayland.windowManager.niri.extraConfig = concatStringsSep "\n" (map (x: ''include "dms/${x}.kdl";'') niriConfigFiles);

  wayland.windowManager.niri.settings.window-rule = [
    {
      # DMS Settings
      match._props = {
        app-id="^com.danklinux.dms$";
        title="Settings|设置";
      };
      open-floating = true;
      shadow.draw-behind-window = false;
    }
  ];

  # Prevent non-existed kdl file from breaking niri
  systemd.user.tmpfiles.rules = map (x: "f %h/.config/niri/dms/${x}.kdl - - - -") niriConfigFiles;
}
