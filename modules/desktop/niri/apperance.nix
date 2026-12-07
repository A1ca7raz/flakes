{ home, ... }:
{
  wayland.windowManager.niri.settings.layout = {
    gaps = 6;
    center-focused-column = "never";

    preset-column-widths._children = [
      { proportion = 1. / 3.; }
      { proportion = 1. / 2.; }
      { proportion = 2. / 3.; }
    ];

    default-column-width.proportion = 0.5;

    focus-ring = {
      width = 2;
      active-color = "#7fc8ff";
      inactive-color = "#505050";
    };

    border.off = [];

    shadow = {
      on = [];
      softness = 12;
      spread = 4;
      offset._props = { x = 2; y = 2; };
      draw-behind-window = true;
      color = "#0007";
    };
  };

  wayland.windowManager.niri.settings.blur = {
    passes = 2;
    offset = 3.0;
    noise = .03;
    saturation = 1.0;
  };
}
