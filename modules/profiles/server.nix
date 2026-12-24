{ self, ... }: {
  flake.nixosModules.profile-server = { pkgs, ... }: {
    boot.kernelPackages = pkgs.linuxPackages_latest;

    imports = [
      self.nixosModules.feature-base
      self.nixosModules.feature-lanzaboote
      self.nixosModules.feature-user-m
    ];

    systemd.tmpfiles.rules = [
      "d /var/lib/power-profiles-daemon 0755 root root -"
      "f+ /var/lib/power-profiles-daemon/state.ini 0644 root root - [State]\\nProfile=balanced"
    ];
  };
}
