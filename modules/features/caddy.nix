{ self, ... }: {
  flake.nixosModules.feature-caddy = { pkgs, ... }: {
    containers.caddy = {
      autoStart = true;
      config = { ... }: {
        networking = {
          defaultGateway = "192.168.18.254";
          defaultGateway6 = {
            address = "fd00:dead:cafe:0018::254";
            interface = "eth0";
          };
          enableIPv6 = true;
          firewall.allowedTCPPorts = [
            80
            443
          ];
          interfaces.eth0.ipv6.addresses = [
            {
              address = "fd00:dead:cafe:0018::101";
              prefixLength = 64;
            }
          ];
          nameservers = [
            "185.222.222.222"
            "45.11.45.11"
            "2a09::"
            "2a11::"
          ];
        };

        nix.enable = false;

        services = {
          anubis.instances."".settings = {
            BIND = "127.0.0.1:8080";
            BIND_NETWORK = "tcp";
            METRICS_BIND = "127.0.0.1:8082";
            METRICS_BIND_NETWORK = "tcp";
            TARGET = "http://127.0.0.1:8081";
          };

          caddy = {
            configFile = pkgs.writeText "Caddyfile" ''
              (anubis) {
                reverse_proxy 127.0.0.1:8080 {
                  header_up X-Real-IP {remote_host}
                }
              }

              vault.cunny.fr {
                @vault-api path /api/* /identity/* /icons/* /notifications/*
                handle @vault-api {
                  reverse_proxy 192.168.18.120:8000
                }

                handle {
                  import anubis
                }
              }

              http://:8081 {
                @vault host vault.cunny.fr
                handle @vault {
                  reverse_proxy 192.168.18.120:8000
                }
              }
            '';
            enable = true;
            openFirewall = false;
          };
        };

        system.stateVersion = "26.05";

        systemd.services.caddy = {
          after = [ "anubis.service" ];
          wants = [ "anubis.service" ];
        };
      };
      hostBridge = "bridge_18";
      localAddress = "192.168.18.101/24";
      privateNetwork = true;
      privateUsers = "pick";
      restartIfChanged = true;
    };

    networking.nat.forwardPorts = [
      {
        destination = "192.168.18.101:443";
        sourcePort = 443;
      }
    ];

    systemd.services."container@caddy" = {
      after = [ "NetworkManager-ensure-profiles.service" ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
      wants = [ "NetworkManager-ensure-profiles.service" ];
    };
  };
}
