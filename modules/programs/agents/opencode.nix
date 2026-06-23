{
  homeModule = { ... }: {
    programs.opencode = {
      enable = true;
      enableMcpIntegration = true;
    };
  };

  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      (c "opencode")
      (ls "opencode")
    ];
  };
}
