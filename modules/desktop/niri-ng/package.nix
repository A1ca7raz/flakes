{
  homeModule = { self, pkgs, ... }: {
    imports = [
      self.homeModules.niri
    ];

    wayland.windowManager.niri.enable = true;

    home.packages = with pkgs; [
      brightnessctl # Screen Brightness Control
      alacritty
    ];
  };

  nixosModule = { pkgs, ... }: {
    xdg.portal.configPackages = [ pkgs.niri-unstable ];
  };
}
