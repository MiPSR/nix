{ inputs, ... }: {
  flake.nixosModules.feature-gui = { pkgs, ... }: {
    hardware.bluetooth.enable = true;

    environment.systemPackages = with pkgs; [
      alsa-utils
      android-tools
      darktable
      (discord.override { withVencord = true; })
      pkgs."fluxer-bin"
      fooyin
      google-chrome
      helix
      (pkgs.appimageTools.wrapType2 {
        pname = "horizon-launcher";
        version = "0.2.139";
        src = pkgs.fetchurl {
          url = "https://github.com/horizon-rust/horizon/releases/download/launcher%400.2.139/horizon-launcher-linux-x86_64.AppImage";
          hash = "sha256-U0FfK1UJ5Hd6L9e4hlLhNYMhONTVY50t96C04sFAA0M=";
        };
      })
      krita
      librewolf
      opencode
      prismlauncher
      pwvucontrol
      scrcpy
      signal-desktop
      stoat-desktop
      # (tetrio-desktop.override { withTetrioPlus = true; })
      thunderbird-esr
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
      gnome.gnome-keyring.enable = true;

      pipewire = {
        alsa = {
          enable = true;
          support32Bit = true;
        };
        enable = true;
        pulse.enable = true;
      };
      printing.enable = true;
      udev.extraRules = ''
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", MODE="0660", TAG+="uaccess"
      '';
      udisks2.enable = true;
      upower.enable = true;
    };
  };
}
