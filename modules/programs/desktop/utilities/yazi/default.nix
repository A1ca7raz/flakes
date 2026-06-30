{ home, pkgs, lib, config, ... }:
let
  inherit (lib)
    mkMerge
    mkIf
  ;
in mkMerge [
{
  programs.yazi = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    shellWrapperName = "yy";
    extraPackages = with pkgs; [
      ueberzugpp

      imagemagick
      mediainfo
    ];

    settings = {
      preview.ueberzug_offset = [ 2 0 0 0 ];
    };

    plugins = with pkgs.yaziPlugins; {
      piper.package = piper;
      mediainfo = {
        package = mediainfo;
      };
    };
  };
}

(mkIf config.wayland.windowManager.niri.enable {
  wayland.windowManager.niri.settings.window-rule = [
    {
      match._props.app-id = "^ueberzugpp";
      open-floating = true;
      open-focused = false;
    }
  ];
})
]
