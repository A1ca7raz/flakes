{
  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      (c "zed")
      (ls "zed")
    ];
  };

  homeModule = { ... }: {
    programs.zed-editor = {
      enable = true;
      enableMcpIntegration = true;
    };
  };
}
