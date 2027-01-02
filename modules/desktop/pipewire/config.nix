{ pkgs, ... }:
let
  # Backport HDMI-only UCM support as a pair. PipeWire supplies HdmiEld
  # when opening the card, which lets ALSA expose independent HDMI outputs.
  pipewire = pkgs.pipewire.overrideAttrs (old: {
    patches = old.patches ++ [
      (pkgs.fetchpatch {
        url = "https://gitlab.freedesktop.org/pipewire/pipewire/-/commit/de9287fdb1e04ee3f07f2e691c5f706cd86df670.patch";
        hash = "sha256-Ddt/UE1ACkVgUTOKf7RqGUK2TPdx/Ve5LuDTHPFQys4=";
      })
    ];
  });

  ucm = pkgs.applyPatches {
    name = "alsa-ucm-hdmi";
    src = "${pkgs.alsa-ucm-conf}/share/alsa";
    # The variable declarations around HiFiComment differ in 1.2.16.1.
    patchFlags = [ "-p1" "-F3" "--no-backup-if-mismatch" ];
    patches = [
      (pkgs.fetchpatch {
        url = "https://github.com/alsa-project/alsa-ucm-conf/commit/c11209db144b433dba3c72de8e3642032e50ef53.patch";
        hash = "sha256-BhEIswjNQSoYgKdMnKUhddtwv+C0To87At7XTqG1UyA=";
      })
    ];
  };
in
{
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    package = pipewire;

    audio.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    # jack.enable = true;
    pulse.enable = true;

    # Keep disconnected ports in Route with available=no for desktop mixers.
    wireplumber.extraConfig."51-display-audio"."monitor.alsa.rules" = [
      {
        matches = [ { "api.alsa.card.name" = "~^HDA (NVidia|.*HDMI)$"; } ];
        actions.update-props."api.acp.auto-port" = true;
      }
    ];
  };

  systemd.user.services.pipewire.environment.ALSA_CONFIG_UCM2 = "${ucm}/ucm2";
  systemd.user.services.wireplumber.environment = {
    ALSA_CONFIG_UCM2 = "${ucm}/ucm2";
    SPA_PLUGIN_DIR = "${pipewire}/lib/spa-0.2";
  };

  # Realtime Priority
  systemd.services.rtkit-daemon.serviceConfig.ExecStart = [
    ""
    "${pkgs.rtkit}/libexec/rtkit-daemon --no-canary"
  ];

  security.pam.loginLimits =
    let
      mkLimit = a: b: c: d: { domain = a; type = b; item = c; value = d; };
    in [
      (mkLimit "@realtime" "-" "rtprio" "98")
      (mkLimit "@realtime" "-" "memlock" "unlimited")
      (mkLimit "@realtime" "-" "nice" "-11")
    ];

  services.udev.extraRules = ''
    # rw access to /dev/cpu_dma_latency to prevent CPUs from going into idle state
    KERNEL=="cpu_dma_latency", GROUP="realtime"
  '';

  users.groups.realtime = {};
}
