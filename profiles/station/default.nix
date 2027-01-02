{ self, lib, templates, ... }:
{
  imports = [ templates.desktop ];

  targetHost = "192.168.10.11";
  targetPort = 48422;
  targetUser = "nomad";
  hostName = "oxygenstation";
  deployAsRoot = true;

  tags = with lib.tags; [
    local internal private physical
  ];

  modules = with self.modules; [
    # desktop.plasma
    desktop.umbriel
    desktop.noctalia

    hardware.amdcpu
    hardware.nvidia
    hardware.cx
    # hardware.bluetooth
    # hardware.deep_sleep
    hardware.nvme
    hardware.tpm
    hardware.xbox
    hardware.power-management

    (programs.desktop.exclude [
      "entertainment.maa"
      "graphics.krita"
      "graphics.gimp"
      "development.jetbrains"
      "development.virt-manager"
      "media.dmlive"
      "browsers.thunderbird"
      "plasma"
      "terminal"
    ])
    programs.agents
    programs.desktop.terminal.alacritty
    programs.desktop.utilities.luciole

    programs.shell.atuin
    programs.shell.starship

    services.common.openssh
    services.desktop.mihomo
    services.desktop.rclone
    services.desktop.chrony
    services.desktop.earlyoom

#     (services.desktop.exclude [
#       "webai"
#     ])
    system.kernel.xanmod
#     system.security.secureboot
    system.bootloader.efi.systemd
    system.security.gnome-keyring
    system.security.polkit
  ];
}
