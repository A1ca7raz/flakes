{
  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      (c "herdr")
    ];
  };

  homeModule = { pkgs, ... }: {
    home.packages = with pkgs; [
      herdr
    ];
  };
}
