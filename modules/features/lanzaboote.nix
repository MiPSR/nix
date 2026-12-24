{ inputs, ... }: {
  flake.nixosModules.feature-lanzaboote = {
    imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

    boot.lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };
  };
}
