{ ... }: {
  flake.nixosModules.feature-tan = { pkgs, ... }: {
    networking.networkmanager.ensureProfiles = {
      environmentFiles = [ "/var/secrets/wifi-tan.env" ];

      profiles.tan-ap = {
        connection = {
          id = "tan-ap";
          uuid = "1a2b3c4d-0000-4000-8000-000000000014";
          type = "wifi";
          master = "1a2b3c4d-0000-4000-8000-000000000001";
          autoconnect = true;
        };
        bridge-port = {
          path-cost = 100;
        };
        wifi = {
          mode = "ap";
          ssid = "尾鳥綻";
          band = "a";
          channel = 52;
          channel-width = 80;
          mac-address = "9c:c9:eb:0b:7e:2e";
        };
        wifi-security = {
          key-mgmt = "sae";
          psk = "$TAN_PSK";
          proto = "rsn;";
          pairwise = "ccmp;";
          group = "ccmp;";
        };
        "802-1x" = {
          auth-timeout = 90;
        };
        ipv4.method = "disabled";
        ipv6.method = "disabled";
      };
    };

    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="net", ATTR{address}=="9c:c9:eb:0b:7e:2e", TAG+="systemd", ENV{SYSTEMD_WANTS}+="tan-bridge-four-address.service"
    '';

    systemd.services.tan-bridge-four-address = {
      description = "Enable four-address mode on the tan WiFi access point";
      after = [ "systemd-udevd.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = pkgs.writeShellScript "tan-bridge-four-address" ''
          for path in /sys/class/net/*; do
            mac="$(cat "$path/permaddr" 2>/dev/null || cat "$path/address" 2>/dev/null)" || continue
            if [ "$mac" = "9c:c9:eb:0b:7e:2e" ]; then
              exec ${pkgs.iw}/bin/iw dev "$(basename "$path")" set 4addr on
            fi
          done
          echo "WiFi interface with MAC 9c:c9:eb:0b:7e:2e not found" >&2
          exit 1
        '';
      };
    };
  };
}
