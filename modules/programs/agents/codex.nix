{
  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      # ".codex"    # FIXME: deprecated
      (c "codex")
    ];
  };

  homeModule = { ... }: {
    programs.codex = {
      enable = true;
      enableMcpIntegration = true;
    };
  };
}
