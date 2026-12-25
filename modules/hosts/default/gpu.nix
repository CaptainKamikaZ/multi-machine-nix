{ config, lib, pkgs, vars, ... }:

let
  gpu = lib.toLower (vars.host.gpu or "amd");
in
lib.mkMerge [
  {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
  }

  (lib.mkIf (gpu == "amd") {
    services.xserver.videoDrivers = [ "amdgpu" ];
  })

  (lib.mkIf (gpu == "intel") {
    hardware.graphics.extraPackages = with pkgs; [
      intel-vaapi-driver
      intel-media-driver
      libvdpau-va-gl
    ];
  })

  (lib.mkIf (gpu == "nvidia") {
    hardware.nvidia = {
      modesetting.enable = true;
      open = false;
      powerManagement.enable = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };

    hardware.nvidia-container-toolkit.enable = true;

    hardware.graphics.extraPackages = with pkgs; [
      nvidia-vaapi-driver
      libva-vdpau-driver
      libvdpau-va-gl
    ];

    services.xserver.videoDrivers = [ "nvidia" "modesetting" ];
  })
]
