{ ... }: {
  flake.nixosModules.host-lana-hardware = { lib, ... }: {
    boot = {
      initrd.availableKernelModules = [
        "ahci"
        "nvme"
        "usbhid"
        "xhci_pci"
      ];
      supportedFilesystems = [ "zfs" ];
      zfs.forceImportRoot = false;
    };

    fileSystems = {
      "/" = {
        device = "/dev/disk/by-uuid/ffcfc516-fc56-4900-b23f-070b4dfe4b13";
        fsType = "f2fs";
      };

      "/boot" = {
        device = "/dev/disk/by-uuid/055A-EC89";
        fsType = "vfat";
        options = [
          "dmask=0077"
          "fmask=0077"
        ];
      };
    };

    networking.hostId = "6c616e61";

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  };
}
