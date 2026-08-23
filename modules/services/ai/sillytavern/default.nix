{ pkgs, config, lib, ... }:
let
  package = pkgs.sillytavern;
  user = "sillytavern";
  group = "sillytavern";
in {
  imports = [
    ./proxy.nix
  ];

  systemd.services.sillytavern = {
    description = "Silly Tavern";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    # required by sillytavern's extension manager
    path = [ pkgs.gitMinimal ];
    environment = {
      XDG_DATA_HOME = "%S";
      SILLYTAVERN_WHITELIST = builtins.toJSON [
        "::1"
        "127.0.0.1"
        "169.254.100.1"
      ];
    };
    serviceConfig = {
      Type = "simple";
      ExecStart = lib.concatStringsSep " " [
        "${lib.getExe package}"
        "--port ${toString config.services.sillytavern.port}"
        "--listen true"
        "--listenAddressIPv4 ${config.services.sillytavern.listenAddressIPv4}"
        "--whitelist true"
      ];
      User = user;
      Group = group;
      Restart = "always";
      StateDirectory = "SillyTavern";
      BindPaths = [
        "%S/SillyTavern/extensions:${package}/lib/node_modules/sillytavern/public/scripts/extensions/third-party"
      ];

      # Security hardening
      CapabilityBoundingSet = [ "" ];
      LockPersonality = true;
      NoNewPrivileges = true;
      PrivateDevices = true;
      PrivateTmp = true;
      ProtectClock = true;
      ProtectControlGroups = true;
      ProtectHome = true;
      ProtectHostname = true;
      ProtectKernelLogs = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      ProtectProc = "invisible";
      ProtectSystem = "strict";
    };
  };

  users.users."${user}" = {
    description = "sillytavern service user";
    isSystemUser = true;
    inherit group;
  };

  users.groups."${group}" = {};

  systemd.tmpfiles.settings.sillytavern = {
    "/var/lib/SillyTavern/data".d = {
      mode = "0700";
      inherit user group;
    };
    "/var/lib/SillyTavern/extensions".d = {
      mode = "0700";
      inherit user group;
    };
    "/var/lib/SillyTavern/config.yaml".C = {
      mode = "0600";
      argument = "${package}/lib/node_modules/sillytavern/default/config.yaml";
      inherit user group;
    };
  };
}
