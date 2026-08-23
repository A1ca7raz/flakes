{ config, pkgs, lib, variables, ... }:
let
  inherit (variables.services.flood) domain;
  proxyListenAddress = variables.services.flood.ip;

  preferences = config.utils.kconfig.qbittorrent.content.Preferences;
  webUIAddress = preferences."WebUI\\Address".value;
  webUIPort = preferences."WebUI\\Port".value;
in
{
  imports = [
    ./config.nix
  ];

  utils.vnet.services.qbittorrent = {
    unit = "qbittorrent";
    privateNetwork = false;
    interfaces.caddy = {
      addresses = "169.254.100.4";
      peer = "proxy";
    };
  };

  utils.caddy.virtualHosts.qbittorrent = {
    hostName = domain;
    listenAddresses = [ proxyListenAddress ];
    serverAliases = [ ];
    enableHTTPS = false;

    routes = [
      {
        handle = [
          {
            handler = "reverse_proxy";
            upstreams = [
              { dial = "${webUIAddress}:${toString webUIPort}"; }
            ];
          }
        ];
      }
    ];
  };

  systemd.services.qbittorrent = {
    documentation = [ "man:qbittorrent-nox(1)" ];
    description = "qBittorrent-nox service";
    wants = [
      "network-online.target"
    ];
    after = [
      "local-fs.target"
      "network-online.target"
      "nss-lookup.target"
    ];
    wantedBy = [
      "multi-user.target"
    ];

    serviceConfig = {
      Type = "exec";
      IPAccounting = true;
      PrivateTmp = false;
      User = "torrent";
      Group = "media";
      TimeoutStopSec = 1800;
      ExecStart = builtins.concatStringsSep " " [
        "${lib.getExe pkgs.qbittorrent-nox}"
        "--profile=/var/lib/qbittorrent"
        "--relative-fastresume"
        "--confirm-legal-notice"
      ];

      StateDirectory = "qbittorrent";
    };
  };

  users.users.torrent = {
    group = "media";
    description = "User of Torrent Downloaders";
    isSystemUser = true;
  };

  users.groups.media.gid = lib.mkDefault 900;
}
