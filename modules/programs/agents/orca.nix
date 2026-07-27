{
  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      (c "orca")
    ];
  };

  homeModule = { pkgs, ... }: {
    home.packages = [
      pkgs.orca-ide
    ];
  };
}
