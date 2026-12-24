{ inputs, ... }: {
  flake.nixosModules.feature-eac = { pkgs, ... }: {
    imports = [
      inputs.chaotic.nixosModules.nyx-cache
      inputs.chaotic.nixosModules.nyx-overlay
    ];

    boot = {
      kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;
      kernelParams = [
        "intel_iommu=on"
        "iommu.passthrough=0"
        "lockdown=integrity"
        "module.sig_enforce=1"
        "sysctl.kernel.kexec_load_disabled=1"
      ];
      loader.systemd-boot.enable = true;
    };

    environment.systemPackages = [
      (import inputs.nixpkgs {
        inherit (pkgs) config;
        system = pkgs.stdenv.hostPlatform.system;
      }).epic-games-launcher
    ];

    programs.nix-ld.libraries = [
      pkgs.stdenv.cc.cc.lib
      pkgs.systemd
    ];

    security = {
      lsm = [
        "lockdown"
        "integrity"
      ];
      polkit = {
        enable = true;
        enablePkexecWrapper = true;
      };
    };

    systemd = {
      package = pkgs.systemd_cachyos-eac;

      services.easyanticheat_eos = {
        description = "Easy Anti-Cheat (Epic Online Services)";
        environment = {
          EAC_MODE_SERVICE = "1";
          NIX_LD = pkgs.stdenv.cc.bintools.dynamicLinker;
          NIX_LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
            pkgs.stdenv.cc.cc.lib
            pkgs.systemd
          ];
        };
        requires = [ "easyanticheat_eos.socket" ];
        serviceConfig = {
          ExecStart = "/usr/local/bin/easyanticheat_eos";
          NonBlocking = true;
          TimeoutStartSec = 10;
          Type = "notify";
        };
        startLimitBurst = 20;
        startLimitIntervalSec = 10;
        unitConfig.ConditionPathExists = "/usr/local/bin/easyanticheat_eos";
      };

      sockets.easyanticheat_eos = {
        socketConfig.ListenSequentialPacket = "@easyanticheat_eos";
        wantedBy = [ "sockets.target" ];
      };

      tmpfiles.rules = [
        "d /usr/local/bin 0755 root root -"
        "d /usr/lib/systemd/system/sockets.target.d 0755 root root -"
      ];
    };
  };
}
