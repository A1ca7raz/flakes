{ self, lib, templates, ... }:
{
  imports = [ templates.desktop ];

  targetHost = "192.168.10.3";
  targetPort = 22;
  targetUser = "nomad";
  hostName = "oxygenlaptop";
  deployAsRoot = true;

  tags = with lib.tags; [
    local internal private physical
    laptop
  ];

  modules = with self.modules; [
    desktop.niri
    desktop.dms
    desktop.greetd

    hardware.amdcpu
    hardware.amdgpu
    hardware.touchpad
    # hardware.deep_sleep
    hardware.nvme
    hardware.printing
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
    ])
    programs.agents
    programs.desktop.plasma.dolphin

    programs.shell.atuni
    programs.shell.starship

    services.common.openssh

    (services.desktop.exclude [
      "webai"
      "sunshine"
    ])
    system.kernel.xanmod
    system.security.secureboot
    system.security.gnome-keyring
    system.security.polkit
  ];
}
