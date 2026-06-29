{ home, ... }:
{
  wayland.windowManager.niri.settings.input = {
    keyboard.numlock = [];

    touchpad = {
      tap = [];
      drag = true;
      natural-scroll = [];
      middle-emulation = [];
      click-method = "clickfinger";
      scroll-method = "two-finger";
      accel-profile = "adaptive";
    };

    mouse.accel-profile = "flat";
  };
}
