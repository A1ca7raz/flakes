{
  homeModule = { self, pkgs, ... }: {
    imports = [
      self.homeModules.niri
    ];

    wayland.windowManager.niri.enable = true;

    home.packages = with pkgs; [
      brightnessctl # Screen Brightness Control
      wev
    ];
  };

  nixosModule = { pkgs, self, ... }: {
    # imports = [ self.nixosModules.niri ];
    programs.niri = {
      enable = true;
      package = pkgs.niri-unstable;
    };
  };
}
