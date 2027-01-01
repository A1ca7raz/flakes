{ home, ... }:
{
  wayland.windowManager.niri.settings = {
    # Allows notification actions and window activation from noctalia
    debug.honor-xdg-activation-with-invalid-serial = [];

    prefer-no-csd = [];

    hotkey-overlay.skip-at-startup = [];

    # environment = {
    #   LANG = "zh_CN.UTF-8";
    #   LC_CTYPE = "en_US.UTF-8";
    # };
  };

  systemd.user.sessionVariables = {
      LANG = "zh_CN.UTF-8";
      LC_CTYPE = "en_US.UTF-8";
  };
}
