{ self, inputs, ... }: {
  flake.nixosConfigurations.homura = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      {
        boot.kernel.sysctl."net.bridge.bridge-nf-call-iptables" = 0;

        networking = {
          firewall.filterForward = true;
          hostName = "homura";
          nameservers = [
            "185.222.222.222"
            "45.11.45.11"
            "2a09::"
            "2a11::"
          ];
          networkmanager.ensureProfiles.profiles = {
            bridge_18 = {
              bridge.stp = false;
              connection = {
                autoconnect = true;
                id = "bridge_18";
                interface-name = "bridge_18";
                type = "bridge";
                uuid = "1a2b3c4d-0000-4000-8000-000000000003";
              };
              ipv4 = {
                addresses = "192.168.18.254/24";
                method = "manual";
              };
              ipv6 = {
                address1 = "fd00:dead:cafe:0018::254/64";
                ignore-auto-dns = true;
                ignore-auto-routes = true;
                method = "manual";
              };
            };

            bridge_36 = {
              bridge.stp = false;
              connection = {
                autoconnect = true;
                id = "bridge_36";
                interface-name = "bridge_36";
                type = "bridge";
                uuid = "1a2b3c4d-0000-4000-8000-000000000005";
              };
              ipv4 = {
                addresses = "192.168.36.254/24";
                method = "manual";
              };
              ipv6 = {
                address1 = "fd00:dead:cafe:0036::254/64";
                ignore-auto-dns = true;
                ignore-auto-routes = true;
                method = "manual";
              };
            };

            bridge_72 = {
              bridge.stp = false;
              connection = {
                autoconnect = true;
                id = "bridge_72";
                interface-name = "bridge_72";
                type = "bridge";
                uuid = "1a2b3c4d-0000-4000-8000-000000000002";
              };
              ipv4 = {
                addresses = "192.168.72.254/24";
                method = "manual";
              };
              ipv6 = {
                address1 = "fd00:dead:cafe:0072::254/64";
                ignore-auto-dns = true;
                ignore-auto-routes = true;
                method = "manual";
              };
            };

            bridge_144 = {
              bridge.stp = false;
              connection = {
                autoconnect = true;
                id = "bridge_144";
                interface-name = "bridge_144";
                type = "bridge";
                uuid = "1a2b3c4d-0000-4000-8000-000000000001";
              };
              ipv4 = {
                addresses = "192.168.144.254/24";
                method = "manual";
              };
              ipv6 = {
                address1 = "fd00:dead:cafe:0144::254/64";
                ignore-auto-dns = true;
                ignore-auto-routes = true;
                method = "manual";
              };
            };

            homura-wan = {
              connection = {
                autoconnect = true;
                id = "homura-wan";
                type = "ethernet";
                uuid = "1a2b3c4d-0000-4000-8000-000000000004";
              };
              ethernet.mac-address = "58:d8:12:90:4f:42";
              ipv4 = {
                dns = "185.222.222.222;45.11.45.11;";
                ignore-auto-dns = true;
                method = "auto";
              };
              ipv6 = {
                dns = "2a09::;2a11::;";
                ignore-auto-dns = true;
                method = "auto";
              };
            };
          };
          nftables = {
            enable = true;
            tables.ipv6-inbound = {
              content = ''
                chain input {
                  type filter hook input priority -10; policy accept;

                  meta nfproto ipv6 meta l4proto icmpv6 accept
                  meta nfproto ipv6 udp sport 547 udp dport 546 accept
                  meta nfproto ipv6 ct state new drop
                }

                chain forward {
                  type filter hook forward priority -10; policy accept;

                  iifname "enp1s0" meta nfproto ipv6 meta l4proto icmpv6 accept
                  iifname "enp1s0" meta nfproto ipv6 ct state new drop
                }
              '';
              family = "inet";
            };
          };
        };

        services.dnsmasq.enable = false;

        system.stateVersion = "26.05";
      }
      self.nixosModules.feature-blocky
      self.nixosModules.feature-caddy
      self.nixosModules.feature-intel-cpu
      self.nixosModules.feature-kea
      self.nixosModules.feature-lan-144
      self.nixosModules.feature-lan-36
      self.nixosModules.feature-minecraft-server
      self.nixosModules.feature-radvd
      self.nixosModules.feature-super-simple-booru-bot
      self.nixosModules.feature-tan
      self.nixosModules.feature-ume
      self.nixosModules.feature-vaultwarden
      self.nixosModules.feature-wireguard
      self.nixosModules.host-homura-hardware
      self.nixosModules.profile-server
    ];
  };
}
