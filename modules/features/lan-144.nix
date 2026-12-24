{ ... }: {
  flake.nixosModules.feature-lan-144 = { ... }: {
    networking.firewall.extraForwardRules = ''
      ip saddr 192.168.144.0/24 ip daddr 192.168.18.0/24 accept
    '';

    networking.firewall.interfaces.bridge_144 = {
      allowedTCPPorts = [ 22 ];
    };

    networking.firewall.interfaces.bridge_18 = {
      allowedTCPPorts = [
        53
        80
        443
        4000
        25565
      ];
      allowedUDPPorts = [
        53
        25565
        51820
      ];
    };

    networking.nat = {
      enable = true;
      enableIPv6 = true;
      externalInterface = "enp1s0";
      forwardPorts = [
        {
          destination = "192.168.18.110:25565";
          sourcePort = 25565;
        }
        {
          destination = "192.168.18.110:25565";
          proto = "udp";
          sourcePort = 25565;
        }
      ];
      internalIPs = [
        "192.168.144.0/24"
        "192.168.18.0/24"
      ];
      internalIPv6s = [
        "fd00:dead:cafe::/48"
      ];
      internalInterfaces = [
        "bridge_144"
        "bridge_18"
      ];
    };

    networking.networkmanager.ensureProfiles.profiles.lan-port = {
      bridge-port = {
        path-cost = 100;
      };
      connection = {
        autoconnect = true;
        id = "lan-port";
        master = "1a2b3c4d-0000-4000-8000-000000000001";
        type = "ethernet";
        uuid = "1a2b3c4d-0000-4000-8000-000000000011";
      };
      ethernet.mac-address = "18:66:da:3e:0c:18";
      ipv4.method = "disabled";
      ipv6.method = "disabled";
    };
  };
}
