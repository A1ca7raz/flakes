{
  nixosModule = { user, lib, pkgs, ... }: with lib; {
    environment.persistence = mkPersistDirsTree user [
      (c "zed")
      (ls "zed")
    ];
  };

  homeModule = { pkgs, ... }: {
    programs.zed-editor = {
      enable = true;
      enableMcpIntegration = true;
    };

    home.packages = with pkgs; [
      shfmt
    ];
  };
}
