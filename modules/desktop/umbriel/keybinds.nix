{ lib, ... }:
{
  programs.umbriel.settings.keybinds = {
    "F1" = { action = "scratchpad-toggle terminal"; repeat = false; };
    "Mod+Shift+Space" = { action = "window-move-to-scratchpad general"; repeat = false; };
    "Mod+Space" = "scratchpad-toggle general";
    "Mod+Ctrl+Space" = { action = "window-restore-from-scratchpad general"; repeat = false; };
    "Mod+Tab" = "scratchpad-focus-next general";

    "Mod+Return" = "spawn alacritty";
    "Mod+T" = "spawn alacritty";
    "Mod+C" = "spawn chromium";
    "Mod+R" = "spawn noctalia msg panel-toggle launcher";
    "Mod+S" = "spawn noctalia msg settings-toggle";
    "Mod+Alt+L" = "spawn loginctl lock-session";
    "Mod+P" = "dpms-off";
    "Mod+Shift+Slash" = "cheatsheet-toggle";
    "Ctrl+Print" = "screenshot-output";
    "Alt+Print" = "screenshot-window";

    "Mod+F" = "window-toggle-maximize";
    "Mod+Shift+F" = "window-toggle-maximize-to-edges";
    "Mod+V" = "window-toggle-floating";
    "Mod+Shift+V" = "window-focus-switch-floating";
    "Mod+Home" = "column-focus-first";
    "Mod+End" = "column-focus-last";
    "Mod+Ctrl+H" = "column-move-left";
    "Mod+Ctrl+J" = "window-move-down";
    "Mod+Ctrl+K" = "window-move-up";
    "Mod+Ctrl+L" = "column-move-right";
    "Mod+Ctrl+Left" = "column-move-left";
    "Mod+Ctrl+Right" = "column-move-right";
    "Mod+Ctrl+Down" = "window-move-down";
    "Mod+Ctrl+Up" = "window-move-up";

    "Mod+Up" = "workspace-previous";
    "Mod+Down" = "workspace-next";
    "Mod+I" = "workspace-previous";
    "Mod+U" = "workspace-next";
    "Mod+WheelUp" = "workspace-previous";
    "Mod+WheelDown" = "workspace-next";
    "Mod+Ctrl+Page_Up" = "column-move-to-workspace-previous";
    "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next";
  } // lib.listToAttrs (map (n:
    lib.nameValuePair "Mod+Ctrl+${toString n}" "window-move-to-workspace --index ${toString n}"
  ) (lib.range 1 9));
}
