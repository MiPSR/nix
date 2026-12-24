{ inputs, ... }: {
  flake.nixosModules.feature-super-simple-booru-bot = { ... }: {
    containers.booru = {
      autoStart = true;
      bindMounts."/var/lib/super-simple-booru-bot" = {
        hostPath = "/var/lib/super-simple-booru-bot";
        isReadOnly = false;
      };
      config = { pkgs, ... }: {
        imports = [ inputs.super-simple-booru-bot.nixosModules.default ];

        networking = {
          defaultGateway = "192.168.18.254";
          defaultGateway6 = {
            address = "fd00:dead:cafe:0018::254";
            interface = "eth0";
          };
          enableIPv6 = true;
          interfaces.eth0.ipv6.addresses = [
            {
              address = "fd00:dead:cafe:0018::140";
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

        services.superSimpleBooruBot = {
          dataDir = "/var/lib/super-simple-booru-bot";
          dbPath = "super-simple-booru-bot.sqlite3";
          enable = true;
          secretsFile = "/var/lib/super-simple-booru-bot/secrets.toml";
        };

        system.stateVersion = "26.05";

        users = {
          groups.super-simple-booru-bot.gid = 997;
          users.super-simple-booru-bot.uid = 997;
        };
      };
      hostBridge = "bridge_18";
      localAddress = "192.168.18.140/24";
      privateNetwork = true;
      restartIfChanged = true;
    };

    systemd.services."container@booru" = {
      after = [ "NetworkManager-ensure-profiles.service" ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
      wants = [ "NetworkManager-ensure-profiles.service" ];
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/super-simple-booru-bot 0700 997 997 -"
    ];
  };
}
