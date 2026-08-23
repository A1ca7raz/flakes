{ variables, ... }:
let
  inherit (variables.services.sillytavern)
    ip
    domain
    ;

  listenPort = 3000;
  serviceAddress = "169.254.100.2";
in
{
  utils.vnet.services.sillytavern = {
    egress.enable = true;
    interfaces.caddy = {
      addresses = serviceAddress;
      peer = "proxy";
    };
  };

  services.sillytavern = {
    port = listenPort;
    listenAddressIPv4 = serviceAddress;
  };

  utils.caddy.virtualHosts.sillytavern = {
    hostName = domain;
    listenAddresses = [ ip ];
    serverAliases = [ ];
    enableHTTPS = false;

    routes = [
      {
        handle = [
          {
            handler = "reverse_proxy";
            upstreams = [
              { dial = "${serviceAddress}:${toString listenPort}"; }
            ];
            # FIXME: delete forward header until account system deployed
            headers.request.delete = [ "X-Forwarded-For" ];
          }
        ];
      }
    ];
  };
}
