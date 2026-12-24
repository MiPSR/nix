{ ... }: {
  flake.nixosModules.feature-wireguard = { pkgs, ... }: {
    containers.wireguard = {
      autoStart = true;
      bindMounts."/var/lib/wireguard" = {
        hostPath = "/var/lib/wireguard";
        isReadOnly = false;
      };
      config = { ... }: {
        boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

        networking = {
          defaultGateway = "192.168.18.254";
          defaultGateway6 = {
            address = "fd00:dead:cafe:0018::254";
            interface = "eth0";
          };
          enableIPv6 = true;
          firewall = {
            allowedUDPPorts = [ 51820 ];
            extraForwardRules = ''
              iifname "wg0" accept
              oifname "wg0" ct state established,related accept
            '';
            filterForward = true;
          };
          interfaces.eth0.ipv6.addresses = [
            {
              address = "fd00:dead:cafe:0018::130";
              prefixLength = 64;
            }
          ];
          nameservers = [
            "185.222.222.222"
            "45.11.45.11"
            "2a09::"
            "2a11::"
          ];
          nftables.enable = true;
          wireguard.interfaces.wg0 = {
            generatePrivateKeyFile = true;
            ips = [ "192.168.67.254/24" ];
            listenPort = 51820;
            peers = [ ];
            privateKeyFile = "/var/lib/wireguard/private.key";
          };
        };

        nix.enable = false;

        system.stateVersion = "26.05";
      };
      hostBridge = "bridge_18";
      localAddress = "192.168.18.130/24";
      privateNetwork = true;
      restartIfChanged = true;
    };

    environment.systemPackages = [ pkgs.qrencode ];

    networking.firewall.extraForwardRules = ''
      ip saddr 192.168.67.0/24 ip daddr 192.168.18.100 tcp dport 53 accept
      ip saddr 192.168.67.0/24 ip daddr 192.168.18.100 udp dport 53 accept
    '';

    networking.interfaces.bridge_18.ipv4.routes = [
      {
        address = "192.168.67.0";
        prefixLength = 24;
        via = "192.168.18.130";
      }
    ];

    networking.nat = {
      forwardPorts = [
        {
          destination = "192.168.18.130:51820";
          proto = "udp";
          sourcePort = 51820;
        }
      ];
      internalIPs = [
        "192.168.67.0/24"
      ];
    };

    systemd.services."container@wireguard" = {
      after = [ "NetworkManager-ensure-profiles.service" ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
      wants = [ "NetworkManager-ensure-profiles.service" ];
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/wireguard 0700 root root -"
    ];
  };
}
