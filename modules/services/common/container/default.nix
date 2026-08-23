{ self, ... }:
{
  imports = [
    self.nixosModules.quadlet
  ];

  virtualisation.quadlet.enable = true;
}
