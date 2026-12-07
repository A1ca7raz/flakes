{
  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      ".kimi-code"
    ];
  };

  homeModule = { pkgs, ... }: {
    home.packages = with pkgs; [
      kimi-code
      nodejs      # For mcp server
      paseo-desktop
    ];
  };
}
