{
  nixosModule = { config, user, ... }: {
    services.displayManager.sessionPackages = [
      config.home-manager.users.${user}.programs.umbriel.package
    ];
  };

  homeModule = { self, pkgs, lib, ... }: {
    imports = [ self.homeModules.umbriel ];

    systemd.user.sessionVariables = {
      LANG = "zh_CN.UTF-8";
      LC_CTYPE = "en_US.UTF-8";
    };

    programs.umbriel = {
      enable = true;
      package = pkgs.umbriel;
      settings = {
        # Keep Umbriel's Noctalia rules and default shortcuts as a base.
        include.files = [ "${pkgs.umbriel}/share/umbriel/config.toml" ];

        output = {
          "ASUSTek COMPUTER INC VG27AQML5A T7LMAS047802" = {
            mode = "2560x1440@300";
            position = [ 0 0 ];
            # Round 16/15 down so wlroots truncates to exactly 2400x1350.
            scale = 1.0666666;
            vrr = "fullscreen";
          };
          "Beihai Century Joint Innovation Technology Co.,Ltd P2710V 0000000000000" = {
            mode = "3840x2160@160";
            position = [ 2400 0 ];
            scale = 1.5;
            vrr = "fullscreen";
          };
        };

        input.mouse.accel_profile = "flat";
        layout.gap = 6;
        appearance.corner_radius = 16;

        # Named scratchpads replace the implicit one used by the stock shortcuts.
        scratchpad = [
          { name = "general"; }
          {
            name = "terminal";
            spawn_when_empty = "alacritty --class alacritty_dropdown";
            hide_when_empty = true;
            capture_launches = false;
            proportional_size = true;
          }
        ];

        window_rule = [
          {
            match.app_id = "^(Alacritty|alacritty_dropdown)$";
            # Alacritty uses opacity = 0, below Umbriel's default blur threshold.
            blur = true;
            blur_ignore_alpha = 0.0;
            blur_client_requests = false;
          }
          {
            match.app_id = "^alacritty_dropdown$";
            default_scratchpad = "terminal";
            default_floating_size = { width = 0.8; height = 0.55; };
            default_position = { anchor = "top"; x = 0; y = 2; };
          }
          {
            match.app_id = "^org[.]keepassxc[.]KeePassXC$";
            default_floating = true;
            title_bar = "on";
          }
          {
            match.app_id = "^ueberzugpp";
            default_floating = true;
            default_focused = false;
          }
        ];

        keybinds = {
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
      };
    };
  };
}
