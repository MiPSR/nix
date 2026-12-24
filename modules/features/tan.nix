{ ... }: {
  flake.nixosModules.feature-tan = { pkgs, ... }: {
    networking.networkmanager = {
      ensureProfiles = {
        environmentFiles = [ "/var/secrets/wifi-tan.env" ];

        profiles.tan-ap = {
          bridge-port = {
            path-cost = 100;
          };
          connection = {
            autoconnect = true;
            id = "tan-ap";
            master = "1a2b3c4d-0000-4000-8000-000000000001";
            type = "wifi";
            uuid = "1a2b3c4d-0000-4000-8000-000000000014";
          };
          ipv4.method = "disabled";
          ipv6.method = "disabled";
          wifi = {
            band = "a";
            channel = 36;
            channel-width = 40;
            mac-address = "9c:c9:eb:0b:7e:2e";
            mode = "ap";
            ssid = "尾鳥綻";
          };
          wifi-security = {
            group = "ccmp;";
            key-mgmt = "sae";
            pairwise = "ccmp;";
            proto = "rsn;";
            psk = "$TAN_PSK";
          };
        };
      };

      wifi.powersave = false;
    };

    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="net", ATTR{address}=="9c:c9:eb:0b:7e:2e", TAG+="systemd", ENV{SYSTEMD_WANTS}+="tan-bridge-four-address.service"
    '';

    systemd.services.tan-bridge-four-address = {
      after = [ "systemd-udevd.service" ];
      description = "Enable four-address mode on the tan WiFi access point";
      serviceConfig = {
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
        RemainAfterExit = true;
        Type = "oneshot";
      };
    };
  };
}
