{ ... }: {
  flake.nixosModules.host-homura-hardware = { lib, ... }: {
    boot.initrd.availableKernelModules = [
      "ahci"
      "sd_mod"
      "sr_mod"
      "usb_storage"
      "usbhid"
      "xhci_pci"
    ];

    fileSystems = {
      "/" = {
        device = "/dev/disk/by-uuid/2b85d666-b4de-4d3f-9be1-f2f1db255275";
        fsType = "f2fs";
      };

      "/boot" = {
        device = "/dev/disk/by-uuid/5942-15FF";
        fsType = "vfat";
        options = [
          "dmask=0077"
          "fmask=0077"
        ];
      };
    };

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  };
}
