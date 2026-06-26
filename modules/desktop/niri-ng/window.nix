{ home, ... }:
let
  defaultWindowRule = {
    background-effect = {
      xray = true;
      blur = true;
    };
    geometry-corner-radius = 10;  # 圆角
    clip-to-geometry = true;  # 剪掉圆角外的窗口内容
    draw-border-with-background = false;  # 禁止边框画到窗口后面
  };

  floatingRule = {
    match._props.is-floating = true;
    background-effect.xray = false;
  };
in {
  wayland.windowManager.niri.settings = {
    window-rule = [
      defaultWindowRule
      floatingRule
    ];
  };
}
