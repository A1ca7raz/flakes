{
  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      ".kimi-code"
    ];
  };

  homeModule = { pkgs, ... }: {
    home.packages = [
      pkgs.kimi-code-unstable
    ];
  };
}
