{
  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      (c "kimi-code")
      (c "paseo")
      (ls "paseo")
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
