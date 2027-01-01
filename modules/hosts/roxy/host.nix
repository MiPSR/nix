{ self, inputs, ... }: {
  flake.nixosConfigurations.roxy = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      {
        programs.fish.shellAliases = {
          ai = "sudo -iu kzk";
          homura = "ssh m@192.168.144.254";
        };

        networking = {
          firewall.allowedUDPPorts = [ 4445 ];
          firewall.interfaces.enp4s0f4u1u4.allowedTCPPorts = [ 22 ];
          hostName = "roxy";
          interfaces.enp4s0f4u1u4.wakeOnLan = {
            enable = true;
            policy = [ "magic" ];
          };
        };
        system.stateVersion = "26.05";
      }
      self.nixosModules.feature-amd-cpu
      self.nixosModules.feature-amdgpu
      self.nixosModules.feature-osu-lazer
      self.nixosModules.feature-ssd
      self.nixosModules.feature-steam
      self.nixosModules.feature-user-kzk
      self.nixosModules.feature-vr
      self.nixosModules.host-roxy-hardware
      self.nixosModules.profile-pc
    ];
  };
}
