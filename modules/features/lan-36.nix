{ ... }: {
  flake.nixosModules.feature-lan-36 = { ... }: {
    networking.nat = {
      enable = true;
      internalIPs = [
        "192.168.36.0/24"
      ];
      internalInterfaces = [
        "bridge_36"
      ];
    };

    networking.networkmanager.ensureProfiles.profiles.lan-36-port = {
      bridge-port = {
        path-cost = 100;
      };
      connection = {
        autoconnect = true;
        id = "lan-36-port";
        master = "1a2b3c4d-0000-4000-8000-000000000005";
        type = "ethernet";
        uuid = "1a2b3c4d-0000-4000-8000-000000000013";
      };
      ethernet.mac-address = "f4:f2:6d:03:a3:2c";
      ipv4.method = "disabled";
      ipv6.method = "disabled";
    };
  };
}
