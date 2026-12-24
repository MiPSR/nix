{ ... }: {
  flake.nixosModules.feature-radvd = { ... }: {
    services.radvd = {
      config = ''
        interface bridge_144 {
          AdvSendAdvert on;
          prefix fd00:dead:cafe:0144::/64 {
            AdvOnLink on;
            AdvAutonomous on;
          };
        };

        interface bridge_72 {
          AdvSendAdvert on;
          prefix fd00:dead:cafe:0072::/64 {
            AdvOnLink on;
            AdvAutonomous on;
          };

          RDNSS 2a09:: 2a11:: {
            AdvRDNSSLifetime 600;
          };
        };

        interface bridge_36 {
          AdvSendAdvert on;
          prefix fd00:dead:cafe:0036::/64 {
            AdvOnLink on;
            AdvAutonomous on;
          };

          RDNSS 2a09:: 2a11:: {
            AdvRDNSSLifetime 600;
          };
        };
      '';
      enable = true;
    };

    systemd.services.radvd = {
      after = [
        "NetworkManager-ensure-profiles.service"
        "network-online.target"
      ];
      wants = [
        "NetworkManager-ensure-profiles.service"
        "network-online.target"
      ];
    };
  };
}
