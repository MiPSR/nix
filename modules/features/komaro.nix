{ ... }: {
  flake.nixosModules.feature-komaro = { ... }: {
    networking.networkmanager.wifi.powersave = false;

    networking.networkmanager.ensureProfiles = {
      environmentFiles = [ "/var/secrets/wifi-komaro.env" ];

      profiles.komaro-ap = {
        connection = {
          id = "komaro-ap";
          uuid = "1a2b3c4d-0000-4000-8000-000000000013";
          type = "wifi";
          autoconnect = true;
        };
        wifi = {
          mode = "ap";
          ssid = "陸奥こまろ";
          band = "a";
          channel = 44;
          channel-width = 40;
          mac-address = "9c:c7:d3:98:3b:23";
        };
        wifi-security = {
          key-mgmt = "sae";
          psk = "$KOMARO_PSK";
          proto = "rsn;";
          pairwise = "ccmp;";
          group = "ccmp;";
        };
        ipv4 = {
          method = "shared";
          address1 = "192.168.10.254/24";
          shared-dhcp-range = "192.168.10.1,192.168.10.99";
        };
        ipv6.method = "disabled";
      };
    };

    networking.firewall.interfaces."wlo1" = {
      allowedUDPPorts = [ 53 67 ];
      allowedTCPPorts = [ 53 ];
    };
  };
}
