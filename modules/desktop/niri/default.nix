{
  nixosModule = { pkgs, lib, user, ... }: {
    programs.niri = {
      enable = true;
      package = pkgs.niri-unstable;
    };

    xdg.portal.configPackages = [ pkgs.niri-unstable ];
  };

  homeModule = { pkgs, lib, ... }: {
    xdg.configFile."niri/config.kdl".text =
      lib.foldGetFile ./config "" (
        f: acc:
        if lib.hasSuffix ".kdl" f
        then builtins.concatStringsSep "\n" [
          acc
          "/* ---- Content of ${f} Begin ---- */"
          (builtins.readFile ./config/${f})
          "/* ---- Content of ${f} End ------ */\n"
        ]
        else acc
      );

    home.packages = with pkgs; [
      brightnessctl # Screen Brightness Control
      alacritty
    ];
  };
}
