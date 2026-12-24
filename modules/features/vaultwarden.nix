{ ... }: {
  flake.nixosModules.feature-vaultwarden = { ... }: {
    containers.vaultwarden = {
      autoStart = true;
      bindMounts = {
        "/run/secrets/vaultwarden.env" = {
          hostPath = "/etc/vaultwarden/secrets.env";
          isReadOnly = true;
        };
        "/var/lib/vaultwarden" = {
          hostPath = "/var/lib/vaultwarden";
          isReadOnly = false;
        };
      };
      config =
        { ... }:
        let
          vaultwardenUid = 1000;
        in
        {
          networking = {
            defaultGateway = "192.168.18.254";
            defaultGateway6 = {
              address = "fd00:dead:cafe:0018::254";
              interface = "eth0";
            };
            enableIPv6 = true;
            firewall.allowedTCPPorts = [
              8000
            ];
            interfaces.eth0.ipv6.addresses = [
              {
                address = "fd00:dead:cafe:0018::120";
                prefixLength = 64;
              }
            ];
            nameservers = [
              "185.222.222.222"
              "45.11.45.11"
              "2a09::"
              "2a11::"
            ];
          };

          nix.enable = false;

          services.vaultwarden = {
            config = {
              DOMAIN = "https://vault.cunny.fr";
              ENABLE_WEBSOCKET = true;
              ROCKET_ADDRESS = "0.0.0.0";
              SIGNUPS_ALLOWED = false;
            };
            enable = true;
            environmentFile = [ "/run/secrets/vaultwarden.env" ];
          };

          system.stateVersion = "26.05";

          users = {
            groups.vaultwarden.gid = vaultwardenUid;
            users.vaultwarden.uid = vaultwardenUid;
          };
        };
      hostBridge = "bridge_18";
      localAddress = "192.168.18.120/24";
      privateNetwork = true;
      restartIfChanged = true;
    };

    systemd.services."container@vaultwarden" = {
      after = [ "NetworkManager-ensure-profiles.service" ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
      wants = [ "NetworkManager-ensure-profiles.service" ];
    };
  };
}
