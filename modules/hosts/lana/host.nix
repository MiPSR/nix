{ self, inputs, ... }: {
  flake.nixosConfigurations.lana = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      {
        networking.hostName = "lana";
        system.stateVersion = "26.05";
      }
      self.nixosModules.feature-amd-cpu
      self.nixosModules.feature-nvidia-pascal
      self.nixosModules.host-lana-hardware
      self.nixosModules.profile-server
    ];
  };
}
