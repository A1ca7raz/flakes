{ pkgs, ... }:
{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.nvidia = {
    open = true;
  };

  environment.systemPackages = [
    pkgs.nvtopPackages.nvidia
  ];

  services.xserver.videoDrivers = [ "nvidia" ];

  # https://wiki.nixos.org/wiki/Accelerated_Video_Playback#NVIDIA
  environment.variables.LIBVA_DRIVER_NAME = "nvidia";
}
