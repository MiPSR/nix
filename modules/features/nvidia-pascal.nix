{ ... }: {
  flake.nixosModules.feature-nvidia-pascal = { ... }: {
    boot.kernelModules = [
      "nvidia"
      "nvidia_drm"
      "nvidia_modeset"
      "nvidia_uvm"
    ];

    hardware = {
      graphics.enable = true;
      nvidia = {
        branch = "legacy_580";
        gsp.enable = false;
        modesetting.enable = true;
        nvidiaPersistenced = true;
        nvidiaSettings = false;
        open = false;
      };
      nvidia-container-toolkit.enable = true;
    };

    services.xserver.videoDrivers = [ "nvidia" ];
  };
}
