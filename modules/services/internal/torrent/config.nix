{ config, lib, ... }:
let
  cfg = config.systemd.services.qbittorrent;

  iface = config.systemd.network.networks.default.matchConfig.Name;
  user = cfg.serviceConfig.User;
  group = cfg.serviceConfig.Group;
  mediaDir = "/mnt/media";
  saveDir = "${mediaDir}/Download";
  torrentDir = "${mediaDir}/Torrents";
  addressIP = address: builtins.head (lib.splitString "/" address);
  webUIInterface = config.utils.vnet.services.qbittorrent.interfaces.caddy;
  webUIAddress = addressIP (builtins.head webUIInterface.addresses);
  proxyAddress = addressIP config.utils.vnet.services.${webUIInterface.peer.service}.endpoint;
in
{
  utils.kconfig.qbittorrent.content = {
    Core.AutoDeleteAddedTorrentFile = "IfAdded";
    LegalNotice.Accepted = true;

    BitTorrent = {
      "MergeTrackersEnabled" = true;
      "Session\\AddExtensionToIncompleteFiles" = false;
      "Session\\AddTorrentStopped" = false;
      "Session\\DefaultSavePath" = saveDir;
      "Session\\DisableAutoTMMByDefault" = false;
      "Session\\ExcludedFileNames" = "";
      "Session\\FinishedTorrentExportDirectory" = "${torrentDir}/complete";
      "Session\\GlobalMaxRatio" = 15;
      "Session\\IgnoreLimitsOnLAN" = true;
      "Session\\Interface" = iface;
      "Session\\InterfaceName" = iface;
      "Session\\PerformanceWarning" = true;
      "Session\\Port" = 63003;
      "Session\\QueueingSystemEnabled" = false;
      "Session\\SSL\\Port" = 47733;
      "Session\\TempPath" = "${saveDir}/.downloading";
      "Session\\TempPathEnabled" = true;
      "Session\\uTPRateLimited" = false;
    };

    Preferences = {
      "General\\Locale" = "zh_CN";
      "MailNotification\\req_auth" = true;
      "WebUI\\Address" = webUIAddress;
      "WebUI\\AuthSubnetWhitelist" = "${proxyAddress}/32";
      "WebUI\\AuthSubnetWhitelistEnabled" = true;
      "WebUI\\LocalHostAuth" = false;
      "WebUI\\Port" = 8082;
      "WebUI\\ReverseProxySupportEnabled" = true;
    };
  };

  systemd.tmpfiles.settings.torrent-downloading = {
    "${saveDir}" = {
      d = {
        mode = "0775";
        inherit user group;
      };
      h.argument = "+C"; # Btrfs NoCOW
    };
    "${torrentDir}".d = {
      mode = "0775";
      inherit user group;
    };
  };

  systemd.services.qbittorrent.serviceConfig.ExecStartPre = [
    "${lib.getExe config.utils.kconfig.qbittorrent.script} $\{STATE_DIRECTORY\}/qBittorrent/config/qBittorrent.conf"
  ];
}
