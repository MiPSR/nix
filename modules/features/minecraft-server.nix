{ self, ... }: {
  flake.nixosModules.feature-minecraft-server = { ... }: {
    containers.minecraft = {
      autoStart = true;
      bindMounts."/var/lib/minecraft" = {
        hostPath = "/var/lib/minecraft";
        isReadOnly = false;
      };
      config = { pkgs, ... }: {
        networking = {
          defaultGateway = "192.168.18.254";
          defaultGateway6 = {
            address = "fd00:dead:cafe:0018::254";
            interface = "eth0";
          };
          enableIPv6 = true;
          firewall = {
            allowedTCPPorts = [ 25565 ];
            allowedUDPPorts = [ 25565 ];
          };
          interfaces.eth0.ipv6.addresses = [
            {
              address = "fd00:dead:cafe:0018::110";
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

        system.stateVersion = "26.05";

        systemd.services.minecraft-server = {
          after = [ "network.target" ];
          description = "Minecraft Fabric Server";
          path = [
            pkgs.jdk25_headless
            pkgs.coreutils
          ];
          serviceConfig = {
            ExecStart = "${pkgs.jdk25_headless}/bin/java -Xms10G -Xmx10G -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+DisableExplicitGC -jar server.jar nogui";
            Group = "minecraft";
            Restart = "on-failure";
            RestartSec = 10;
            SuccessExitStatus = [
              0
              130
              143
            ];
            User = "minecraft";
            WorkingDirectory = "/var/lib/minecraft";
          };
          wantedBy = [ "multi-user.target" ];
        };

        systemd.tmpfiles.rules = [ "d /var/lib/minecraft 0770 minecraft minecraft -" ];

        users = {
          groups.minecraft.gid = 999;
          users.minecraft = {
            group = "minecraft";
            home = "/var/lib/minecraft";
            isSystemUser = true;
            uid = 999;
          };
        };
      };
      hostBridge = "bridge_18";
      localAddress = "192.168.18.110/24";
      privateNetwork = true;
      restartIfChanged = true;
    };

    systemd.services."container@minecraft" = {
      after = [ "NetworkManager-ensure-profiles.service" ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
      wants = [ "NetworkManager-ensure-profiles.service" ];
    };
  };
}
