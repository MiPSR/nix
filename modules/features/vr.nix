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
          encoder = {
            codec = "h265";
            encoder = "vaapi";
          };
          tcp-only = true;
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
