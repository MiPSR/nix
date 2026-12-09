{ ... }: {
  flake.nixosModules.feature-lan-36 = { ... }: {
    networking.networkmanager.ensureProfiles.profiles.lan-36-port = {
      connection = {
        id = "lan-36-port";
        uuid = "1a2b3c4d-0000-4000-8000-000000000013";
        type = "ethernet";
        master = "1a2b3c4d-0000-4000-8000-000000000005";
        autoconnect = true;
      };
      bridge-port = {
        path-cost = 100;
      };
      ethernet.mac-address = "f4:f2:6d:03:a3:2c";
      ipv4.method = "disabled";
      ipv6.method = "disabled";
    };

    containers.kea-36 = {
      autoStart = true;
      restartIfChanged = true;
      privateNetwork = true;
      hostBridge = "bridge_36";
      localAddress = "192.168.36.100/24";

      config = { ... }: {
        system.stateVersion = "26.05";

        networking.enableIPv6 = false;
        nix.enable = false;

        networking.defaultGateway = "192.168.36.254";
        networking.nameservers = [
          "185.222.222.222"
          "45.11.45.11"
        ];

        networking.firewall.allowedUDPPorts = [ 67 ];

        services.kea.dhcp4 = {
          enable = true;
          settings = {
            interfaces-config.interfaces = [ "eth0" ];
            lease-database = {
              name = "/var/lib/kea/dhcp4.leases";
              persist = true;
              type = "memfile";
            };
            valid-lifetime = 43200;
            renew-timer = 21600;
            rebind-timer = 37800;
            subnet4 = [
              {
                id = 1;
                subnet = "192.168.36.0/24";
                interface = "eth0";
                pools = [
                  {
                    pool = "192.168.36.1 - 192.168.36.99";
                  }
                ];
                option-data = [
                  {
                    name = "routers";
                    data = "192.168.36.254";
                  }
                  {
                    name = "domain-name-servers";
                    data = "185.222.222.222, 45.11.45.11";
                  }
                  {
                    name = "domain-name";
                    data = "lan";
                  }
                  {
                    name = "broadcast-address";
                    data = "192.168.36.255";
                  }
                  {
                    name = "subnet-mask";
                    data = "255.255.255.0";
                  }
                ];
              }
            ];
          };
        };
      };
    };

    networking.nat = {
      enable = true;
      internalIPs = [
        "192.168.36.0/24"
      ];
      internalInterfaces = [
        "bridge_36"
      ];
    };

    systemd.services."container@kea-36" = {
      after = [
        "NetworkManager-ensure-profiles.service"
        "network-online.target"
      ];
      wants = [
        "NetworkManager-ensure-profiles.service"
        "network-online.target"
      ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
    };
  };
}
