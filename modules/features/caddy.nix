{ self, ... }: {
  flake.nixosModules.feature-caddy = { pkgs, ... }: {
    containers.caddy = {
      autoStart = true;
      restartIfChanged = true;
      privateNetwork = true;
      hostBridge = "bridge_18";
      localAddress = "192.168.18.101/24";

      config = { ... }: {
        system.stateVersion = "26.05";

        networking.enableIPv6 = true;
        networking.interfaces.eth0.ipv6.addresses = [
          {
            address = "fd00:dead:cafe:0018::101";
            prefixLength = 64;
          }
        ];
        networking.defaultGateway6 = {
          address = "fd00:dead:cafe:0018::254";
          interface = "eth0";
        };

        nix.enable = false;

        networking.defaultGateway = "192.168.18.254";
        networking.nameservers = [
          "185.222.222.222"
          "45.11.45.11"
          "2a09::"
          "2a11::"
        ];

        networking.firewall.allowedTCPPorts = [
          80
          443
        ];

        services.caddy = {
          enable = true;
          openFirewall = false;

          configFile = pkgs.writeText "Caddyfile" ''
            vault.cunny.fr {
              reverse_proxy 192.168.18.120:8000
            }
          '';
        };
      };
    };

    networking.nat.forwardPorts = [
      {
        sourcePort = 443;
        destination = "192.168.18.101:443";
      }
    ];

    systemd.services."container@caddy" = {
      after = [ "NetworkManager-ensure-profiles.service" ];
      wants = [ "NetworkManager-ensure-profiles.service" ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
    };
  };
}
