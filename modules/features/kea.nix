{ ... }: {
  flake.nixosModules.feature-kea = { ... }: {
    containers.kea = {
      autoStart = true;
      config = { ... }: {
        boot.kernel.sysctl."net.ipv4.ip_forward" = 0;

        networking = {
          defaultGateway = {
            address = "192.168.144.254";
            interface = "eth0";
          };
          enableIPv6 = false;
          firewall.allowedUDPPorts = [ 67 ];
          interfaces = {
            "veth-kea-36".ipv4.addresses = [
              {
                address = "192.168.36.100";
                prefixLength = 24;
              }
            ];
            "veth-kea-72".ipv4.addresses = [
              {
                address = "192.168.72.100";
                prefixLength = 24;
              }
            ];
          };
          nameservers = [
            "185.222.222.222"
            "45.11.45.11"
          ];
        };

        nix.enable = false;

        services.kea.dhcp4 = {
          enable = true;
          settings = {
            interfaces-config.interfaces = [
              "eth0"
              "veth-kea-36"
              "veth-kea-72"
            ];
            lease-database = {
              name = "/var/lib/kea/dhcp4.leases";
              persist = true;
              type = "memfile";
            };
            rebind-timer = 37800;
            renew-timer = 21600;
            subnet4 = [
              {
                id = 1;
                interface = "eth0";
                option-data = [
                  {
                    data = "192.168.144.255";
                    name = "broadcast-address";
                  }
                  {
                    data = "lan";
                    name = "domain-name";
                  }
                  {
                    data = "192.168.18.100";
                    name = "domain-name-servers";
                  }
                  {
                    data = "192.168.144.254";
                    name = "routers";
                  }
                  {
                    data = "255.255.255.0";
                    name = "subnet-mask";
                  }
                ];
                pools = [
                  {
                    pool = "192.168.144.1 - 192.168.144.99";
                  }
                ];
                subnet = "192.168.144.0/24";
              }
              {
                id = 2;
                interface = "veth-kea-36";
                option-data = [
                  {
                    data = "192.168.36.255";
                    name = "broadcast-address";
                  }
                  {
                    data = "lan";
                    name = "domain-name";
                  }
                  {
                    data = "185.222.222.222, 45.11.45.11";
                    name = "domain-name-servers";
                  }
                  {
                    data = "192.168.36.254";
                    name = "routers";
                  }
                  {
                    data = "255.255.255.0";
                    name = "subnet-mask";
                  }
                ];
                pools = [
                  {
                    pool = "192.168.36.1 - 192.168.36.99";
                  }
                ];
                subnet = "192.168.36.0/24";
              }
              {
                id = 3;
                interface = "veth-kea-72";
                option-data = [
                  {
                    data = "192.168.72.255";
                    name = "broadcast-address";
                  }
                  {
                    data = "lan";
                    name = "domain-name";
                  }
                  {
                    data = "185.222.222.222, 45.11.45.11";
                    name = "domain-name-servers";
                  }
                  {
                    data = "192.168.72.254";
                    name = "routers";
                  }
                  {
                    data = "255.255.255.0";
                    name = "subnet-mask";
                  }
                ];
                pools = [
                  {
                    pool = "192.168.72.1 - 192.168.72.99";
                  }
                ];
                subnet = "192.168.72.0/24";
              }
            ];
            valid-lifetime = 43200;
          };
        };

        system.stateVersion = "26.05";
      };
      extraVeths = {
        veth-kea-36 = {
          hostBridge = "bridge_36";
        };
        veth-kea-72 = {
          hostBridge = "bridge_72";
        };
      };
      hostBridge = "bridge_144";
      localAddress = "192.168.144.100/24";
      privateNetwork = true;
      restartIfChanged = true;
    };

    systemd.services."container@kea" = {
      after = [
        "NetworkManager-ensure-profiles.service"
        "network-online.target"
      ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
      wants = [
        "NetworkManager-ensure-profiles.service"
        "network-online.target"
      ];
    };
  };
}
