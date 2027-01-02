{ ... }:
{
  programs.umbriel.settings = {
    appearance.border_width = 2;
    appearance.corner_radius = 16;

    appearance.blur = {
      include_title_bar = true;
      optimized = false;
    };
    colors.border.focused = "#7aa3ff80";
    layout.gap = 6;
  };
}
