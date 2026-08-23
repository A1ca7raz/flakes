{ variables, ... }:
{
  imports = [
    ./virtualhost.nix
  ];

  services.caddy = {
    enable = true;
    # acmeCA = variables.misc.acme-endpoint;
  };

  # Reverse proxy netns
  utils.vnet.services.proxy = {
    unit = "caddy";
    endpoint = "169.254.100.1";
    # egress.enable = true;
    interfaces = {
      proxy-global = {
        gateway = "global";
        addresses = variables.services.caddy.cidr;
      };
      proxy-local = {
        gateway = "local";
        addresses = variables.services.caddy2.cidr;
      };
    };
  };

  systemd.services.caddy.serviceConfig = {
    # Light-weight Harden
    AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
    CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
    LimitNOFILE = 1048576;
    PrivateTmp = true;
    ProtectSystem = "strict";
    ProtectProc = "invisible";
    RemoveIPC = true;
    ProtectControlGroups = true;
    ProtectKernelTunables = true;
  };
}
