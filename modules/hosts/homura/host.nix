{ self, inputs, ... }: {
  flake.nixosConfigurations.homura = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      ({
        networking.hostName = "homura";
        system.stateVersion = "26.05";

        networking.networkmanager.ensureProfiles.profiles = {
          bridge_144 = {
            connection = {
              id = "bridge_144";
              uuid = "1a2b3c4d-0000-4000-8000-000000000001";
              type = "bridge";
              interface-name = "bridge_144";
              autoconnect = true;
            };
            bridge.stp = false;
            ipv4 = {
              method = "manual";
              addresses = "192.168.144.254/24";
            };
            ipv6 = {
              method = "manual";
              address1 = "fd00:dead:cafe:0144::254/64";
              ignore-auto-routes = true;
              ignore-auto-dns = true;
            };
          };

          bridge_72 = {
            connection = {
              id = "bridge_72";
              uuid = "1a2b3c4d-0000-4000-8000-000000000002";
              type = "bridge";
              interface-name = "bridge_72";
              autoconnect = true;
            };
            bridge.stp = false;
            ipv4 = {
              method = "manual";
              addresses = "192.168.72.254/24";
            };
            ipv6 = {
              method = "manual";
              address1 = "fd00:dead:cafe:0072::254/64";
              ignore-auto-routes = true;
              ignore-auto-dns = true;
            };
          };

          bridge_18 = {
            connection = {
              id = "bridge_18";
              uuid = "1a2b3c4d-0000-4000-8000-000000000003";
              type = "bridge";
              interface-name = "bridge_18";
              autoconnect = true;
            };
            bridge.stp = false;
            ipv4 = {
              method = "manual";
              addresses = "192.168.18.254/24";
            };
            ipv6 = {
              method = "manual";
              address1 = "fd00:dead:cafe:0018::254/64";
              ignore-auto-routes = true;
              ignore-auto-dns = true;
            };
          };

          bridge_36 = {
            connection = {
              id = "bridge_36";
              uuid = "1a2b3c4d-0000-4000-8000-000000000005";
              type = "bridge";
              interface-name = "bridge_36";
              autoconnect = true;
            };
            bridge.stp = false;
            ipv4 = {
              method = "manual";
              addresses = "192.168.36.254/24";
            };
            ipv6 = {
              method = "manual";
              address1 = "fd00:dead:cafe:0036::254/64";
              ignore-auto-routes = true;
              ignore-auto-dns = true;
            };
          };

          homura-wan = {
            connection = {
              id = "homura-wan";
              uuid = "1a2b3c4d-0000-4000-8000-000000000004";
              type = "ethernet";
              autoconnect = true;
            };
            ethernet.mac-address = "58:d8:12:90:4f:42";
            ipv4 = {
              method = "auto";
              ignore-auto-dns = true;
              dns = "185.222.222.222;45.11.45.11;";
            };
            ipv6 = {
              method = "auto";
              ignore-auto-dns = true;
              dns = "2a09::;2a11::;";
            };
          };
        };

        networking.nftables.enable = true;
        networking.firewall.filterForward = true;

        networking.nftables.tables.ipv6-inbound = {
          family = "inet";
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
        };

        services.radvd = {
          enable = true;
          config = ''            interface bridge_144 {
              AdvSendAdvert on;
              prefix fd00:dead:cafe:0144::/64 {
                AdvOnLink on;
                AdvAutonomous on;
              };
            };

            interface bridge_72 {
              AdvSendAdvert on;
              prefix fd00:dead:cafe:0072::/64 {
                AdvOnLink on;
                AdvAutonomous on;
              };

              RDNSS 2a09:: 2a11:: {
                AdvRDNSSLifetime 600;
              };
            };

            interface bridge_36 {
              AdvSendAdvert on;
              prefix fd00:dead:cafe:0036::/64 {
                AdvOnLink on;
                AdvAutonomous on;
              };

              RDNSS 2a09:: 2a11:: {
                AdvRDNSSLifetime 600;
              };
            };
          '';
        };

        systemd.services.radvd = {
          after = [
            "NetworkManager-ensure-profiles.service"
            "network-online.target"
          ];
          wants = [
            "NetworkManager-ensure-profiles.service"
            "network-online.target"
          ];
        };

        boot.kernel.sysctl."net.bridge.bridge-nf-call-iptables" = 0;

        services.dnsmasq.enable = false;

        networking.nameservers = [
          "185.222.222.222"
          "45.11.45.11"
          "2a09::"
          "2a11::"
        ];
      })
      ({ pkgs, ... }: {
        systemd.services.power-profile-default = {
          description = "Set the default power profile";
          wantedBy = [ "multi-user.target" ];
          after = [ "power-profiles-daemon.service" ];
          requires = [ "power-profiles-daemon.service" ];
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced";
          };
        };
      })
      self.nixosModules.host-homura-hardware
      self.nixosModules.profile-server
      self.nixosModules.feature-caddy
      self.nixosModules.feature-lan-miyu
      self.nixosModules.feature-lan-36
      self.nixosModules.feature-minecraft-server
      self.nixosModules.feature-super-simple-booru-bot
      self.nixosModules.feature-tan
      self.nixosModules.feature-ume
      self.nixosModules.feature-vaultwarden
      self.nixosModules.feature-wireguard
    ];
  };
}
