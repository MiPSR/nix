{
  description = "M's flake.";

  inputs = {
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    horizon = {
      url = "github:horizon-rust/horizon";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree.url = "github:vic/import-tree";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    roxysu = {
      url = "github:Yon-Luc/Roxysu";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    super-simple-booru-bot.url = "github:MiPSR/super-simple-booru-bot";
    super-simple-defaults.url = "github:MiPSR/super-simple-defaults";
    # Upstream uses git's SHA-256 object format, which Nix's github: fetcher
    # can't resolve (it expects a sha1 rev), so fetch the archive instead.
    super-simple-file-manager = {
      url = "https://github.com/MiPSR/super-simple-file-manager/archive/refs/heads/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    super-simple-randr = {
      url = "github:MiPSR/super-simple-wlr-randr-gui";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    super-simple-theme-enforcer = {
      url = "github:MiPSR/super-simple-theme-enforcer";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ (inputs.import-tree ./modules) ];
      systems = [ "x86_64-linux" ];
    };
}
