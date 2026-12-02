{
  config,
  pkgs,
  util,
  lib,
  ...
}:
{
  nixpkgs.config.allowlistedLicenses = with lib.licenses; [
    nvidiaCuda
    nvidiaCudaRedist
  ];
  nixpkgs.config.allowUnfreePackages = [
    "nvidia-x11"
  ];
  services.xserver.videoDrivers = [ "nvidia" ];
  boot.blacklistedKernelModules = [
    "nouveau"
    "amdgpu"
  ];
  boot.kernelModules = [ "nvidia" ];
  boot.kernelParams = [
    "nvidia_drm.modeset=1"
    "nvidia_drm.fbdev=1"
  ];
  environment.variables = {
    LIBVA_DRIVER_NAME = "nvidia";
    VDPAU_DRIVER = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
  };
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = false;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  environment.systemPackages = [ pkgs.nvtopPackages.nvidia ];
}
