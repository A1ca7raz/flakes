{
  homeModule = { pkgs, ... }: {
    programs.git = {
      enable = true;
      settings.user = {
        name = "A1ca7raz";
        email = "7345998+A1ca7raz@users.noreply.github.com";
      };

      settings.alias = {
        br = "branch";
        ci = "commit";
        co = "checkout";
        st = "status";
      };
    };

    home.packages = [
      pkgs.gh     # GitHub CLI
    ];
  };

  nixosModule = { user, lib, ... }:
    with lib; mkPersistDirsModule user [
      (c "gh")
    ];
}
