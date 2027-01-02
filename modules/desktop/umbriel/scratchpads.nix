{ ... }:
{
  # Named scratchpads replace the implicit one used by the stock shortcuts.
  programs.umbriel.settings.scratchpad = [
    { name = "general"; }
    {
      name = "terminal";
      spawn_when_empty = "alacritty --class alacritty_dropdown";
      hide_when_empty = true;
      capture_launches = false;
      proportional_size = true;
    }
  ];
}
