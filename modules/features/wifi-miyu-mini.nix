{ ... }: {
  flake.nixosModules.feature-wifi-miyu-mini = { pkgs, ... }: {
    networking.networkmanager.ensureProfiles = {
      environmentFiles = [ "/var/secrets/wifi-miyu.env" ];

      profiles.miyu-ap = {
        connection = {
          id = "miyu-ap";
          uuid = "1a2b3c4d-0000-4000-8000-000000000012";
          type = "wifi";
          master = "1a2b3c4d-0000-4000-8000-000000000002";
          autoconnect = true;
        };
        bridge-port = {
          path-cost = 100;
        };
        wifi = {
          mode = "ap";
          ssid = "미유";
          band = "bg";
          channel = 6;
          mac-address = "98:ba:5f:3c:84:a1";
        };
        wifi-security = {
          key-mgmt = "sae";
          psk = "$MIYU_PSK";
          proto = "rsn;";
          pairwise = "ccmp;";
          group = "ccmp;";
        };
        ipv4.method = "disabled";
        ipv6.method = "disabled";
      };
    };

    containers.wifi-kea = {
      autoStart = true;
      restartIfChanged = true;
      privateNetwork = true;
      hostBridge = "bridge_wifi_100";
      localAddress = "192.168.100.100/24";

      config = { ... }: {
        system.stateVersion = "26.05";

        networking.enableIPv6 = false;
        nix.enable = false;

        networking.defaultGateway = "192.168.100.254";
        networking.nameservers = [
          "192.168.244.100"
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
                subnet = "192.168.100.0/24";
                interface = "eth0";
                pools = [
                  {
                    pool = "192.168.100.1 - 192.168.100.99";
                  }
                ];
                option-data = [
                  {
                    name = "routers";
                    data = "192.168.100.254";
                  }
                  {
                    name = "domain-name-servers";
                    data = "192.168.244.100";
                  }
                  {
                    name = "domain-name";
                    data = "lan";
                  }
                  {
                    name = "broadcast-address";
                    data = "192.168.100.255";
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
        "192.168.100.0/24"
      ];
      internalInterfaces = [
        "bridge_wifi_100"
      ];
    };

    networking.firewall.extraForwardRules = ''
      ip saddr 192.168.100.0/24 ip daddr 192.168.244.101 tcp dport 80 accept

      ip saddr 192.168.100.0/24 ip daddr 192.168.244.100 udp dport 53 accept
      ip saddr 192.168.100.0/24 ip daddr 192.168.244.100 tcp dport 53 accept
      ip saddr 192.168.100.0/24 ip daddr 192.168.244.100 tcp dport 4000 accept
    '';

    networking.nftables.tables.wifi-miyu-containment = {
      family = "inet";
      content = ''
        chain forward {
          type filter hook forward priority -10; policy accept;

          ip saddr 192.168.100.0/24 ip daddr {
            10.0.0.0/8,
            172.16.0.0/12,
            192.168.144.0/24
          } reject
        }
      '';
    };

    networking.firewall.extraInputRules = ''
      iifname "bridge_wifi_100" ct state established,related accept
      iifname "bridge_wifi_100" counter drop comment "no host access from wifi"
    '';

    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="net", ATTR{address}=="98:ba:5f:3c:84:a1", TAG+="systemd", ENV{SYSTEMD_WANTS}+="wifi-bridge-four-address.service"
    '';

    systemd.services.wifi-bridge-four-address = {
      description = "Enable four-address mode on the WiFi access point";
      after = [ "systemd-udevd.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = pkgs.writeShellScript "wifi-bridge-four-address" ''
          for path in /sys/class/net/*; do
            mac="$(cat "$path/permaddr" 2>/dev/null || cat "$path/address" 2>/dev/null)" || continue
            if [ "$mac" = "98:ba:5f:3c:84:a1" ]; then
              exec ${pkgs.iw}/bin/iw dev "$(basename "$path")" set 4addr on
            fi
          done
          echo "WiFi interface with MAC 98:ba:5f:3c:84:a1 not found" >&2
          exit 1
        '';
      };
    };

    systemd.services."container@wifi-kea" = {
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
