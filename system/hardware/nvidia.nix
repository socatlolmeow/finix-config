{ config, pkgs, ... }:

{
  boot.kernelModules = [ "nvidia" ];

  hardware = {
    nvidia = {
      enable = true;
      package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
      modesetting.enable = true;
      kernelModule = "closed";
      videoAcceleration = true;
      gsp.enable = true;
    };

    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };
 
  environment.systemPackages = with pkgs; [
    nvtop
    vulkan-tools
    mesa-demos
  ];
}
