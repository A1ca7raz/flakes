{
  # TODO: 换 valent
  nixosModule = { user, lib, ... }: {
    environment.persistence = with lib; mkPersistDirsTree user [
      (c "kdeconnect")
    ];
  };

  homeModule = { pkgs, ... }: {
    services.kdeconnect = {
      enable = true;
    };
  };
}
