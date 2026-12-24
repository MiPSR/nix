{ inputs, ... }: {
  flake.nixosModules.feature-osu-lazer =
    { pkgs, ... }:
    let
      lazerFixed = pkgs.writeShellScriptBin "lazer!fixed" ''
        exec ${pkgs.gamescope}/bin/gamescope -w 1600 -h 900 -r 240 -f -- "osu!" "$@"
      '';

      lazerFixedDesktop = pkgs.makeDesktopItem {
        categories = [ "Game" ];
        desktopName = "lazer!fixed";
        exec = "lazer!fixed";
        icon = "osu";
        name = "lazer!fixed";
        startupNotify = true;
        terminal = false;
      };
    in
    {
      imports = [ inputs.roxysu.nixosModules.default ];

      environment.systemPackages = [
        pkgs.gamescope
        lazerFixed
        lazerFixedDesktop
        pkgs.osu-lazer-bin
      ];

      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
          icu
          stdenv.cc.cc.lib
        ];
      };

      programs.roxysu = {
        enable = true;
        # roxysu probes electron_42..60 and trips over removed aliases in newer
        # nixpkgs; pin it to the current electron instead.
        package = inputs.roxysu.packages.x86_64-linux.default.override {
          electron = pkgs.electron;
        };
      };
    };
}
