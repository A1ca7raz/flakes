{ lib, config, variables, ... }:
let
  inherit (lib)
    optional
    optionalString
    mkForce
  ;

  inherit (variables.services.postgresql)
    ip
    cidr
  ;

  cfg = config.utils.vnet.enable;

  localIPs = [ "127.0.0.1" "::1" ];

  remoteIPs = optional cfg ip;
in
{
  utils.vnet.services.postgresql = {
    interfaces.global = {
      gateway = "global";
      addresses = cidr;
    };
  };

  services.postgresql = {
    settings.listen_addresses = mkForce (
      builtins.concatStringsSep
        ", "
        (localIPs ++ remoteIPs)
    );

    # Allow access from private wired network
    authentication = optionalString cfg ''
      host all all 192.168.0.0/16 md5
    '';
  };
}
