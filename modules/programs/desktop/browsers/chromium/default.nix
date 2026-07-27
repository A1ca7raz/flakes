{
  nixosModule = { user, lib, ... }:
    with lib; mkPersistDirsModule user [
      (c "chromium")
    ];

  homeModule = { pkgs, ... }: {
    programs.chromium = {
      enable = true;
      package = pkgs.ungoogled-chromium-drm;
    };

    xdg.mimeApps.defaultApplications =
      let
        chromium = "chromium-browser.desktop";
      in {
        "x-scheme-handler/http" = chromium;
        "x-scheme-handler/https" = chromium;
        "text/html" = chromium;
      };
  };
}
