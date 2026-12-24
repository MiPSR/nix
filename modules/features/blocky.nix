{ ... }: {
  flake.nixosModules.feature-blocky = { ... }: {
    containers.blocky = {
      autoStart = true;
      config = { ... }: {
        networking = {
          defaultGateway = "192.168.18.254";
          defaultGateway6 = {
            address = "fd00:dead:cafe:0018::254";
            interface = "eth0";
          };
          enableIPv6 = true;
          firewall = {
            allowedTCPPorts = [
              53
              4000
            ];
            allowedUDPPorts = [ 53 ];
          };
          interfaces.eth0.ipv6.addresses = [
            {
              address = "fd00:dead:cafe:0018::100";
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

        services.blocky = {
          enable = true;

          settings = {
            blocking = {
              allowlists.blocklistproject = [
                ''
                  *.nhentai.net
                ''
                ''
                  *.saucenao.com
                ''
              ];

              clientGroupsBlock.default = [ "blocklistproject" ];

              denylists.blocklistproject = [
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/abuse.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/adobe.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/ads.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/basic.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/crypto.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/drugs.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/fortnite.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/fraud.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/gambling.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/malware.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/phishing.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/piracy.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/porn.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/ransomware.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/redirect.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/scam.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/smart-tv.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/tiktok.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/tracking.txt"
                "https://raw.githubusercontent.com/blocklistproject/Lists/main/vaping.txt"
              ];

              loading.refreshPeriod = "24h";
            };

            bootstrapDns = [
              "tcp+udp:185.222.222.222"
              "tcp+udp:45.11.45.11"
            ];

            customDNS.mapping."mabbox.bytel.fr" = "192.168.1.254";

            ports = {
              dns = "192.168.18.100:53";
              http = "192.168.18.100:4000";
            };

            rateLimit = {
              enable = true;
              rate = 20;
            };

            upstreams = {
              groups.default = [
                "https://doh.dns.sb/dns-query"
                "tcp-tls:dot.dns.sb"
              ];
              strategy = "parallel_best";
            };
          };
        };

        system.stateVersion = "26.05";
      };
      hostBridge = "bridge_18";
      localAddress = "192.168.18.100/24";
      privateNetwork = true;
      restartIfChanged = true;
    };

    systemd.services."container@blocky" = {
      after = [ "NetworkManager-ensure-profiles.service" ];
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
      wants = [ "NetworkManager-ensure-profiles.service" ];
    };
  };
}
