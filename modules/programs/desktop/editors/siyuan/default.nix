{
  homeModule = { pkgs, ... }: {
    home.packages = [
      # pkgs.siyuan-unlock
    ];
  };

  nixosModule = { user, lib, ... }:
    with lib; mkPersistDirsModule user [
      (c "siyuan")
    ];
}
