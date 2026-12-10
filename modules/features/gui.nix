{ inputs, ... }: {
  flake.nixosModules.feature-gui = { pkgs, ... }: {
    hardware.bluetooth.enable = true;

    environment.systemPackages = with pkgs; [
      alsa-utils
      anomaly-hex
      darktable
      (discord.override { withVencord = true; })
      pkgs."fluxer-canary-bin"
      fooyin
      google-chrome
      helix
      heroic
      # inputs.horizon.packages.x86_64-linux.horizon-launcher
      jdk
      krita
      librewolf
      opencode
      opencode-desktop
      prismlauncher
      pwvucontrol
      signal-desktop
      stoat-desktop
      thunderbird-esr
      vesktop
      wlr-randr
      inputs.super-simple-randr.packages.x86_64-linux.default
      inputs.super-simple-defaults.packages.x86_64-linux.default
      inputs.super-simple-file-manager.packages.x86_64-linux.default
      inputs.super-simple-theme-enforcer.packages.x86_64-linux.default
    ];

    fonts = {
      fontDir.enable = true;

      fontconfig = {
        defaultFonts = {
          emoji = [ "Noto Color Emoji" ];
          monospace = [
            "Roboto Mono"
            "RobotoMono Nerd Font"
          ];
          sansSerif = [
            "Noto Sans CJK JP"
            "Roboto"
          ];
          serif = [
            "Noto Serif CJK JP"
            "Roboto Serif"
          ];
        };
        enable = true;
      };

      packages = with pkgs; [
        nerd-fonts.roboto-mono
        nerd-fonts.symbols-only
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        noto-fonts-color-emoji
        roboto
        roboto-mono
        roboto-serif
      ];
    };

    hardware.opentabletdriver.enable = true;

    i18n.inputMethod = {
      enable = true;
      fcitx5 = {
        addons = with pkgs; [ fcitx5-mozc ];
        waylandFrontend = true;
      };
      type = "fcitx5";
    };

    programs.appimage = {
      enable = true;
      binfmt = true;
    };

    security.rtkit.enable = true;
    services = {
      flatpak.enable = true;

      pipewire = {
        alsa = {
          enable = true;
          support32Bit = true;
        };
        enable = true;
        extraConfig.pipewire."50-clock" = {
          "context.properties" = {
            "clock.power-of-two-quantum" = false;
            "default.clock.allowed-rates" = [
              192000
              44100
            ];
            "default.clock.min-quantum" = 512;
            "default.clock.quantum" = 512;
            "default.clock.rate" = 192000;
          };
        };
        pulse.enable = true;
      };
      printing.enable = true;
      udev.extraRules = ''
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", MODE="0660", TAG+="uaccess"
      '';
      udisks2.enable = true;
      upower.enable = true;
    };

    systemd.services.power-profile-default = {
      description = "Set the default power profile";
      wantedBy = [ "multi-user.target" ];
      after = [ "power-profiles-daemon.service" ];
      requires = [ "power-profiles-daemon.service" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set power-saver";
      };
    };
  };
}
