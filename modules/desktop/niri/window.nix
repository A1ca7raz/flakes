{ home, ... }:
let
  defaultWindowRule = {
    background-effect = {
      xray = false;
      blur = true;
    };
    geometry-corner-radius = 10;  # 圆角
    clip-to-geometry = true;  # 剪掉圆角外的窗口内容
    draw-border-with-background = false;  # 禁止边框画到窗口后面
  };

  defaultLayerRule = {
    background-effect = {
      xray = false;
    };
  };
in {
  wayland.windowManager.niri.settings = {
    window-rule = [
      defaultWindowRule

      {
        match._props.app-id = "^org.keepassxc.KeePassXC$";
        open-floating = true;
      }

      {
        match._props = {
          app-id = "^org.gnome.Nautilus$";
          title = "Open File";
        };
        open-floating = true;
      }
    ];

    layer-rule = [
      defaultLayerRule
    ];
  };
}
