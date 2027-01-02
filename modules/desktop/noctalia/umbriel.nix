# https://docs.noctalia.dev/noctalia/v5.8.0/compositor-settings/umbriel/?section=window-rules#window-rules
{ ... }:
{
  programs.umbriel.settings.window_rule = [
    {
      match.app_id = "^dev.noctalia.Noctalia$";
      default_floating = true;
      title_bar = "off";
    }
  ];

  programs.umbriel.settings.layer_rule = [
    {
      match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$";
      blur = true;
      blur_ignore_alpha = 0.6;
      blur_optimized = false;
    }
  ];
}
