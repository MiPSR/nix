{ ... }: {
  flake.nixosModules.feature-komaro = { ... }: {
    networking = {
      firewall.interfaces."wlo1" = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [
          53
          67
        ];
      };

      networkmanager = {
        ensureProfiles = {
          environmentFiles = [ "/var/secrets/wifi-komaro.env" ];

          profiles.komaro-ap = {
            connection = {
              autoconnect = true;
              id = "komaro-ap";
              type = "wifi";
              uuid = "1a2b3c4d-0000-4000-8000-000000000013";
            };
            ipv4 = {
              address1 = "192.168.10.254/24";
              method = "shared";
              shared-dhcp-range = "192.168.10.1,192.168.10.99";
            };
            ipv6.method = "disabled";
            wifi = {
              band = "a";
              channel = 44;
              channel-width = 40;
              mac-address = "9c:c7:d3:98:3b:23";
              mode = "ap";
              ssid = "陸奥こまろ";
            };
            wifi-security = {
              group = "ccmp;";
              key-mgmt = "sae";
              pairwise = "ccmp;";
              proto = "rsn;";
              psk = "$KOMARO_PSK";
            };
          };
        };

        wifi.powersave = false;
      };
    };
  };
}
