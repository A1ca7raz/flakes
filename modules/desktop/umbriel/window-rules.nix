{ ... }:
{
  programs.umbriel.settings.window_rule = [
    {
      match.is_floating = true;
      title_bar = "on";
    }
    {
      match.app_id = "^(Alacritty|alacritty_dropdown)$";
      # Alacritty uses opacity = 0, below Umbriel's default blur threshold.
      blur = true;
      blur_optimized = false;
      blur_ignore_alpha = 0.0;
      blur_client_requests = false;
      title_bar = "off";
    }
    {
      match.app_id = "^alacritty_dropdown$";
      default_scratchpad = "terminal";
      default_floating_size = { width = 0.8; height = 0.5; };
      default_position = { anchor = "top"; x = 0; y = 2; };
    }
    {
      match.app_id = "^org[.]keepassxc[.]KeePassXC$";
      default_floating = true;
    }
    {
      match.app_id = "^dev[.]noctalia[.]luciole$";
      default_floating = true;
    }
    {
      match.app_id = "^com[.]ayugram[.]desktop$";
      default_floating = true;
    }
    {
      match.app_id = "^ueberzugpp";
      default_floating = true;
      default_focused = false;
    }
  ];
}
