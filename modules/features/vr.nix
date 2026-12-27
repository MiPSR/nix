{ self, ... }: {
  flake.nixosModules.feature-vr = { pkgs, ... }: {
    boot.kernelModules = [ "uinput" ];

    environment.systemPackages = with pkgs; [
      alcom
      bs-manager
      wayvr
    ];

    services.wivrn = {
      config = {
        enable = true;
        json = {
          application = [ pkgs.wayvr ];
        };
      };
      enable = true;
      highPriority = true;
      openFirewall = true;
      steam = {
        importOXRRuntimes = true;
        package = pkgs.steam;
      };
    };
  };
}
