{ ... }:
{
  wayland.windowManager.niri.settings.binds = {
    XF86AudioRaiseVolume = {
      _props.allow-when-locked = true;
      spawn = [ "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.1+" "-l" "1.0" ];
    };
    XF86AudioLowerVolume = {
      _props.allow-when-locked = true;
      spawn = [ "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.1-" ];
    };
    XF86AudioMute = {
      _props.allow-when-locked = true;
      spawn = [ "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle" ];
    };
    XF86AudioMicMute = {
      _props.allow-when-locked = true;
      spawn = [ "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle" ];
    };
    XF86AudioPlay = {
      _props.allow-when-locked = true;
      spawn = [ "playerctl" "play-pause" ];
    };
    XF86AudioStop = {
      _props.allow-when-locked = true;
      spawn = [ "playerctl" "stop" ];
    };
    XF86AudioPrev = {
      _props.allow-when-locked = true;
      spawn = [ "playerctl" "previous" ];
    };
    XF86AudioNext = {
      _props.allow-when-locked = true;
      spawn = [ "playerctl" "next" ];
    };
    XF86MonBrightnessUp = {
      _props.allow-when-locked = true;
      spawn = [ "brightnessctl" "--class=backlight" "set" "+10%" ];
    };
    XF86MonBrightnessDown = {
      _props.allow-when-locked = true;
      spawn = [ "brightnessctl" "--class=backlight" "set" "10%-" ];
    };
  };
}
