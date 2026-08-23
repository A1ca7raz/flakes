{ config
, lib
, pkgs
, ...
}:
let
  cfg = config.utils.caddy;
  caddyCfg = config.services.caddy;
  jsonFormat = pkgs.formats.json { };

  jsonObject = lib.types.submodule {
    freeformType = jsonFormat.type;
  };

  route = lib.types.submodule {
    freeformType = jsonFormat.type;

    options.match = lib.mkOption {
      type = lib.types.nonEmptyListOf jsonObject;
      default = [{ }];
      description = ''
        Native Caddy JSON matcher sets. The virtual host's names are added to
        every matcher set automatically.
      '';
    };
  };

  formatListenAddress = address:
    if lib.hasInfix ":" address && !lib.hasPrefix "[" address then
      "[${address}]"
    else
      address;

  defaultListen = host:
    let
      port = toString (if host.enableHTTPS then caddyCfg.httpsPort else caddyCfg.httpPort);
    in
    if host.listenAddresses == [ ] then
      [ ":${port}" ]
    else
      map (address: "${formatListenAddress address}:${port}") host.listenAddresses;

  normalizeHost = name: host:
    let
      names = lib.unique ([ host.hostName ] ++ host.serverAliases);
      listen = lib.sort builtins.lessThan (lib.unique (
        if host.listen == null then defaultListen host else host.listen
      ));
      addHostMatcher = routeConfig: routeConfig // {
        match = map (matcher: matcher // { host = names; }) routeConfig.match;
      };
    in
    {
      inherit (host) enableHTTPS;
      inherit listen name;
      routes = map addHostMatcher host.routes;
    };

  hosts = lib.mapAttrsToList normalizeHost cfg.virtualHosts;
  hostsByListen = lib.groupBy (host: builtins.toJSON host.listen) hosts;
  groupedListenAddresses = lib.mapAttrsToList
    (_: groupedHosts: (builtins.head groupedHosts).listen)
    hostsByListen;
  allListenAddresses = lib.concatLists groupedListenAddresses;

  mkServer = listenKey: groupedHosts:
    lib.nameValuePair
      "virtual-host-${builtins.substring 0 12 (builtins.hashString "sha256" listenKey)}"
      ({
        inherit (builtins.head groupedHosts) listen;
        routes = lib.concatMap (host: host.routes) groupedHosts;
      }
      // lib.optionalAttrs (!(builtins.head groupedHosts).enableHTTPS) {
        automatic_https.disable = true;
      });

  servers = lib.mapAttrs' mkServer hostsByListen;
in
{
  options.utils.caddy.virtualHosts = lib.mkOption {
    type = lib.types.attrsOf (lib.types.submodule ({ name, ... }: {
      options = {
        hostName = lib.mkOption {
          type = lib.types.str;
          default = name;
          description = "Canonical hostname for this virtual host.";
        };

        serverAliases = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Additional hostnames served by this virtual host.";
        };

        listenAddresses = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [ "192.0.2.1" "2001:db8::1" ];
          description = ''
            Host interfaces to bind to. The HTTP or HTTPS port is appended
            according to `enableHTTPS`.
          '';
        };

        enableHTTPS = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = ''
            Whether to enable Caddy automatic HTTPS for this virtual host.
            When disabled, the default listener uses `services.caddy.httpPort`.
          '';
        };

        listen = lib.mkOption {
          type = lib.types.nullOr (lib.types.nonEmptyListOf lib.types.str);
          default = null;
          example = [ "192.0.2.1:443" ];
          description = ''
            Native Caddy JSON listener addresses. When unset, this is derived
            from `listenAddresses` and the matching Caddy HTTP(S) port.
          '';
        };

        routes = lib.mkOption {
          type = lib.types.listOf route;
          default = [ ];
          example = lib.literalExpression ''
            [
              {
                handle = [
                  {
                    handler = "reverse_proxy";
                    upstreams = [ { dial = "127.0.0.1:3000"; } ];
                  }
                ];
              }
            ]
          '';
          description = ''
            Native Caddy JSON routes for this virtual host. Host matchers for
            `hostName` and `serverAliases` are inserted automatically.
          '';
        };
      };
    }));
    default = { };
  };

  config = lib.mkIf (caddyCfg.enable && cfg.virtualHosts != { }) {
    assertions = [
      {
        assertion = lib.all
          (host:
            host.listen != null
            || (if host.enableHTTPS then caddyCfg.httpsPort != null else caddyCfg.httpPort != null))
          (lib.attrValues cfg.virtualHosts);
        message = "Caddy JSON virtual hosts require the matching HTTP(S) port or an explicit virtualHosts.<name>.listen.";
      }
      {
        assertion =
          builtins.length allListenAddresses
          == builtins.length (lib.unique allListenAddresses);
        message = "Caddy JSON virtual hosts may share listeners only when their complete listen lists are identical.";
      }
      {
        assertion = lib.all
          (groupedHosts:
            let
              enableHTTPS = (builtins.head groupedHosts).enableHTTPS;
            in
            lib.all (host: host.enableHTTPS == enableHTTPS) groupedHosts)
          (lib.attrValues hostsByListen);
        message = "Caddy JSON virtual hosts sharing listeners must use the same enableHTTPS value.";
      }
    ];

    services.caddy.settings.apps.http = {
      inherit servers;
    }
    // lib.optionalAttrs (caddyCfg.httpPort != null) { http_port = caddyCfg.httpPort; }
    // lib.optionalAttrs (caddyCfg.httpsPort != null) { https_port = caddyCfg.httpsPort; };
  };
}
