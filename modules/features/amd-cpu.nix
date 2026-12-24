{ ... }: {
  flake.nixosModules.feature-amd-cpu = { ... }: {
    boot = {
      kernelModules = [ "kvm-amd" ];
      kernelParams = [ "amd_iommu=on" ];
    };
    hardware.cpu.amd.updateMicrocode = true;
  };
}
