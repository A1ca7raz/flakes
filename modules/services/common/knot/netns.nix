{ variables, ... }:
let
  inherit (variables.services.ns)
    cidr
  ;
in {
  utils.vnet.services.knot = {
    interfaces.anycast = {
      gateway = "global";
      addresses = cidr;
      defaultRoute = true;
    };
  };

  # FIX:
  # error: config, failed to create temporary directory (unknown system error)
  # critical: failed to open configuration database '' (not enough memory)
  systemd.services.knot.serviceConfig.ReadWritePaths = [ "/tmp" ];

  services.knot.settings.server = {
    listen = [
      "0.0.0.0"
      "::"
    ];
    # listen-quic = listenIPs;
  };
}
