{ self, ... }: {
  flake.nixosModules.profile-pc-eac = {
    imports = [
      self.nixosModules.feature-base
      self.nixosModules.feature-eac
      self.nixosModules.feature-gui
      self.nixosModules.feature-umbriel
      self.nixosModules.feature-user-m
    ];

    systemd.tmpfiles.rules = [
      "d /var/lib/power-profiles-daemon 0755 root root -"
      "f+ /var/lib/power-profiles-daemon/state.ini 0644 root root - [State]\\nProfile=power-saver"
    ];
  };
}
