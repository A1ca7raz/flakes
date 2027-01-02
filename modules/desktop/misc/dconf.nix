{ user, lib, ... }:
{
  programs.dconf.enable = true;

  environment.persistence = lib.mkPersistDirsTree user [
    (lib.c "dconf")
  ];
}
