{
  homeModule = { pkgs, self, lib, config, ... }: {
    imports = [
      self.homeModules.noctalia
      ./niri.nix
    ];

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
    };
  };

  nixosModule = { lib, user, ... }: {
    environment.persistence = lib.mkPersistDirsTree user [
      (lib.c "noctalia/plugins")
    ];
  };
}
