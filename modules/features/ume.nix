{ ... }: {
  flake.nixosModules.feature-ume = { pkgs, ... }: {
    networking.firewall.extraInputRules = ''
      iifname "bridge_72" ct state established,related accept
      iifname "bridge_72" counter drop comment "no host access from wifi"
    '';

    networking.nat = {
      enable = true;
      internalIPs = [
        "192.168.72.0/24"
      ];
      internalInterfaces = [
        "bridge_72"
      ];
    };

    networking.networkmanager = {
      ensureProfiles = {
        environmentFiles = [ "/var/secrets/wifi-ume.env" ];

        profiles.ume-ap = {
          bridge-port = {
            path-cost = 100;
          };
          connection = {
            autoconnect = true;
            id = "ume-ap";
            master = "1a2b3c4d-0000-4000-8000-000000000002";
            type = "wifi";
            uuid = "1a2b3c4d-0000-4000-8000-000000000012";
          };
          ipv4.method = "disabled";
          ipv6.method = "disabled";
          wifi = {
            band = "bg";
            channel = 6;
            mac-address = "98:ba:5f:3c:84:a1";
            mode = "ap";
            ssid = "水之江梅";
          };
          wifi-security = {
            group = "ccmp;";
            key-mgmt = "sae";
            pairwise = "ccmp;";
            proto = "rsn;";
            psk = "$UME_PSK";
          };
        };
      };

      wifi.powersave = false;
    };

    networking.nftables.tables.wifi-ume-containment = {
      content = ''
        chain forward {
          type filter hook forward priority -10; policy accept;

          ip saddr 192.168.72.0/24 ip daddr {
            10.0.0.0/8,
            172.16.0.0/12,
            192.168.18.0/24,
            192.168.144.0/24
          } reject
        }
      '';
      family = "inet";
    };

    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="net", ATTR{address}=="98:ba:5f:3c:84:a1", TAG+="systemd", ENV{SYSTEMD_WANTS}+="wifi-bridge-four-address.service"
    '';

    systemd.services.wifi-bridge-four-address = {
      after = [ "systemd-udevd.service" ];
      description = "Enable four-address mode on the WiFi access point";
      serviceConfig = {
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
        RemainAfterExit = true;
        Type = "oneshot";
      };
    };
  };
}
