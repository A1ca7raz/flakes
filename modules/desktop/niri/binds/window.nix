{ ... }:
{
  wayland.windowManager.niri.settings.binds = {
    ## Action
    "Mod+F".maximize-column = [];
    "Mod+Shift+F".maximize-window-to-edges = [];
    "Mod+Page_Down".maximize-column = [];
    "Mod+Page_Up".maximize-window-to-edges = [];

    "Mod+Q" = {
      _props.repeat = false;
      close-window = [];
    };

    "Mod+V".toggle-window-floating = [];
    "Mod+Shift+V".switch-focus-between-floating-and-tiling = [];

    "Mod+O" = {
      _props.repeat = false;
      toggle-overview = [];
    };

    ## Focus
    "Mod+Up".focus-workspace-up = [];
    "Mod+Down".focus-workspace-down = [];
    "Mod+Left".focus-column-left = [];
    "Mod+Right".focus-column-right = [];

    "Mod+Home".focus-column-first = [];
    "Mod+End".focus-column-last = [];

    "Mod+H".focus-column-left = [];
    "Mod+J".focus-window-down = [];
    "Mod+K".focus-window-up = [];
    "Mod+L".focus-column-right = [];
    "Mod+U".focus-workspace-down = [];
    "Mod+I".focus-workspace-up = [];

    "Mod+WheelScrollDown" = {
      _props.cooldown-ms = 150;
      focus-workspace-down = [];
    };
    "Mod+WheelScrollUp" = {
      _props.cooldown-ms = 150;
      focus-workspace-up = [];
    };
    "Mod+WheelScrollRight" = {
      _props.cooldown-ms = 150;
      focus-column-right = [];
    };
    "Mod+WheelScrollLeft" = {
      _props.cooldown-ms = 150;
      focus-column-left = [];
    };

    ## Move
    "Mod+Ctrl+Left".move-column-left = [];
    "Mod+Ctrl+Down".move-window-down = [];
    "Mod+Ctrl+Up".move-window-up = [];
    "Mod+Ctrl+Right".move-column-right = [];

    "Mod+Ctrl+Home".move-column-to-first = [];
    "Mod+Ctrl+End".move-column-to-last = [];

    "Mod+Ctrl+H".move-column-left = [];
    "Mod+Ctrl+J".move-window-down = [];
    "Mod+Ctrl+K".move-window-up = [];
    "Mod+Ctrl+L".move-column-right = [];

    "Mod+Ctrl+Page_Down".move-column-to-workspace-down = [];
    "Mod+Ctrl+Page_Up".move-column-to-workspace-up = [];

    "Mod+Ctrl+WheelScrollDown" = {
      _props.cooldown-ms = 150;
      move-column-to-workspace-down = [];
    };
    "Mod+Ctrl+WheelScrollUp" = {
      _props.cooldown-ms = 150;
      move-column-to-workspace-up = [];
    };
    "Mod+Ctrl+WheelScrollRight" = {
      _props.cooldown-ms = 150;
      move-column-right = [];
    };
    "Mod+Ctrl+WheelScrollLeft" = {
      _props.cooldown-ms = 150;
      move-column-left = [];
    };
  };
}
