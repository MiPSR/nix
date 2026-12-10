{ ... }: {
  flake.nixosModules.feature-wireguard = { pkgs, ... }: {
    systemd.tmpfiles.rules = [
      "d /var/lib/wireguard 0700 root root -"
    ];

    containers.wireguard = {
      autoStart = true;
      restartIfChanged = true;
      privateNetwork = true;
      hostBridge = "bridge_18";
      localAddress = "192.168.18.130/24";

      bindMounts."/var/lib/wireguard" = {
        hostPath = "/var/lib/wireguard";
        isReadOnly = false;
      };

      config = { ... }: {
        boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

        networking.enableIPv6 = true;
        networking.interfaces.eth0.ipv6.addresses = [
          {
            address = "fd00:dead:cafe:0018::130";
            prefixLength = 64;
          }
        ];
        networking.defaultGateway6 = {
          address = "fd00:dead:cafe:0018::254";
          interface = "eth0";
        };

        networking.defaultGateway = "192.168.18.254";

        networking.firewall = {
          allowedUDPPorts = [ 51820 ];
          extraForwardRules = ''
            iifname "wg0" accept
            oifname "wg0" ct state established,related accept
          '';
          filterForward = true;
        };

        networking.nameservers = [
          "185.222.222.222"
          "45.11.45.11"
          "2a09::"
          "2a11::"
        ];
        networking.nftables.enable = true;

        networking.wireguard.interfaces.wg0 = {
          generatePrivateKeyFile = true;
          ips = [ "192.168.67.254/24" ];
          listenPort = 51820;
          peers = [ ];
          privateKeyFile = "/var/lib/wireguard/private.key";
        };

        nix.enable = false;

        system.stateVersion = "26.05";
      };
    };

    networking.firewall = {
      extraForwardRules = ''
        ip saddr 192.168.67.0/24 ip daddr 192.168.18.100 tcp dport 53 accept
        ip saddr 192.168.67.0/24 ip daddr 192.168.18.100 udp dport 53 accept
      '';
    };

    networking.nat.forwardPorts = [
      {
        sourcePort = 51820;
        destination = "192.168.18.130:51820";
        proto = "udp";
      }
    ];

    networking.nat.internalIPs = [
      "192.168.67.0/24"
    ];

    networking.interfaces.bridge_18.ipv4.routes = [
      {
        address = "192.168.67.0";
        prefixLength = 24;
        via = "192.168.18.130";
      }
    ];

    environment.systemPackages = [ pkgs.qrencode ];

    systemd.services."container@wireguard" = {
      after = [ "NetworkManager-ensure-profiles.service" ];
      wants = [ "NetworkManager-ensure-profiles.service" ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
    };
  };
}
