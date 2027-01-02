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
      gvfs = {
        package = gvfs;
        setup = true;
        settings = {
          save_path = ".cache/yazi/gvfs.private";
          save_path_automounts = ".cache/yazi/gvfs_automounts.private";
        };
      };
    };

    keymap = {
      mgr.prepend_keymap = [
        { on = [ "M" "m" ]; run = "plugin gvfs -- select-then-mount --jump"; desc = "Select device then mount"; }
        { on = [ "M" "u" ]; run = "plugin gvfs -- select-then-unmount"; desc = "Select device then unmount"; }
        { on = [ "M" "a" ]; run = "plugin gvfs -- add-mount"; desc = "Add a GVFS mount URI"; }
        { on = [ "M" "e" ]; run = "plugin gvfs -- edit-mount"; desc = "Edit a GVFS mount URI"; }
        { on = [ "M" "r" ]; run = "plugin gvfs -- remove-mount"; desc = "Remove a GVFS mount URI"; }
      ];
    };
  };
}

(mkIf (config.wayland.windowManager.niri.enable or false) {
  wayland.windowManager.niri.settings.window-rule = [
    {
      match._props.app-id = "^ueberzugpp";
      open-floating = true;
      open-focused = false;
    }
  ];
})
]
