{ ... }: {
  flake.nixosModules.host-ui-hardware = { lib, ... }: {
    boot = {
      initrd = {
        availableKernelModules = [
          "ahci"
          "nvme"
          "usbhid"
          "xhci_pci"
        ];

        luks.devices."master".device = "/dev/disk/by-uuid/6a44765f-4f46-4a62-8818-e514fe476b40";
        luks.devices."slave".device = "/dev/disk/by-uuid/38126f0b-2501-48c0-9efd-f566f44bb166";
      };

      kernelModules = [ "kvm-amd" ];
    };

    fileSystems = {
      "/" = {
        device = "/dev/mapper/master";
        fsType = "f2fs";
      };

      "/boot" = {
        device = "/dev/disk/by-uuid/AAF6-0B43";
        fsType = "vfat";
        options = [
          "dmask=0077"
          "fmask=0077"
        ];
      };

      "/mnt/slave" = {
        device = "/dev/mapper/slave";
        fsType = "f2fs";
      };
    };

    hardware.cpu.amd.updateMicrocode = true;

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  };
}
