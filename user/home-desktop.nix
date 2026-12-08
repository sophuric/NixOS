args@{
  osConfig,
  config,
  util,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./home-headless.nix
    ./mime.nix
    ./modules/niri/niri.nix
    ./modules/kitty.nix
    ./modules/waybar.nix
    ./modules/screenshot-scripts.nix
    ./modules/lock.nix
    ./modules/emoji-picker.nix
  ];

  fonts.fontconfig = {
    enable = true;
    hinting = "none";
    subpixelRendering = "none"; # some monitors are oriented differently
    defaultFonts = {
      serif = [ "Liberation Serif" ];
      sansSerif = [ "Ubuntu Sans" ];
      monospace = [
        "Cartograph CF"
        "Fira Code"
        "FiraCode Nerd Font Mono"
        "Fira Mono"
      ];
      emoji = [ "Twitter Color Emoji" ];
    };
  };

  catppuccin = lib.attrsets.genAttrs [ "cursors" "mpv" "obs" "fuzzel" "mako" ] (_: {
    enable = true;
  });

  qt = {
    platformTheme.name = "kvantum";
    style.name = "kvantum";
    enable = true;
  };

  home = {
    packages =
      with pkgs;
      [
        # fonts
        (import ./util/cartograph-cf.nix args)
        liberation_ttf
        ubuntu-sans
        twitter-color-emoji
        fira-mono
        fira-code
        nerd-fonts.fira-code
        # desktop tools
        xwayland-satellite
        egl-wayland
        glfw
        swayosd
        pavucontrol
        kdePackages.ksshaskpass
        gimp
        qpdfview
        nemo
        libnotify
        dconf
        songrec
        playerctl
        signal-desktop
        nemo-fileroller
        file-roller
        qdirstat
        dragon-drop
        (pkgs.writeShellApplication {
          name = "toggle-swayidle";
          runtimeInputs = [
            pkgs.swayidle
            pkgs.libnotify
          ];
          text = ''
            if systemctl --user is-active --quiet swayidle.service; then
              systemctl --user stop swayidle.service
              notify-send -- "Disabled auto-lock"
            else
              systemctl --user start swayidle.service
              notify-send -- "Enabled auto-lock"
            fi
          '';
        })
        hunspell
      ]
      ++ (map (x: pkgs.hunspellDicts.${builtins.substring 0 (util.firstIndexOf x ".") x}) (
        [ osConfig.i18n.defaultLocale ] ++ osConfig.i18n.extraLocales
      ))
      ++ config.xdg.portal.extraPortals;

    sessionVariables = {
      SSH_ASKPASS_REQUIRE = "prefer";
      SSH_ASKPASS = "ksshaskpass";

      NIXOS_OZONE_WL = "1";
      SDL_VIDEODRIVER = "wayland,x11";
      MOZ_ENABLE_WAYLAND = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      _JAVA_AWT_WM_NONREPARENTING = "1";
    };

    pointerCursor = {
      enable = true;
      dotIcons.enable = true;
      gtk.enable = true;
      size = 32;
    };
  };

  xdg.enable = true;
  xdg.userDirs.enable = true;
  xdg.userDirs.setSessionVariables = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };

  gtk = {
    enable = true;
    font = {
      name = builtins.head config.fonts.fontconfig.defaultFonts.sansSerif;
      size = 12;
    };
    theme =
      let
        size = "standard";
        shade = if config.catppuccin.flavor == "latte" then "light" else "dark";
      in
      with config.catppuccin;
      {
        # The official Catppuccin GTK port is deprecated, so I'm using another GTK theme
        name = "Catppuccin-GTK-${lib.toSentenceCase accent}-${lib.toSentenceCase shade}";
        package = pkgs.magnetic-catppuccin-gtk.override {
          inherit shade;
          inherit size;
          accent = [ accent ];
          tweaks = (if (flavor == "frappe" || flavor == "macchiato") then [ flavor ] else [ ]) ++ [
            "outline"
          ];
        };
      };
    gtk4.theme = config.gtk.theme;
    gtk3.theme = config.gtk.theme;
  };

  programs = {
    feh.enable = true;

    mpv = {
      enable = true;
      scripts = with pkgs.mpvScripts; [
        mpris
        sponsorblock
      ];
      config = {
        screenshot-dir = "~/screenshots/";
        vo = "gpu";
        hwdec = "auto";
        profile = "gpu-hq";
        gpu-context = "wayland";
        script-opts = "osc-timems=yes";
        keep-open = true;
        audio-display = false;
        prefetch-playlist = true;
        save-position-on-quit = true;
        resume-playback = true;
      };
    };

    obs-studio = {
      enable = true;
      plugins = [ pkgs.obs-studio-plugins.wlrobs ];
    };

    fuzzel = {
      enable = true;
      settings = {
        main = {
          font = "sans-serif:size=16";
          line-height = 36;
          match-mode = "fzf";
        };
        border = {
          width = 4;
          radius = 40;
        };
      };
    };
  };

  services = {
    mako = {
      enable = true;
      settings = {
        anchor = "bottom-right";
        output = "DP-1";
        border-radius = 12;
        font = "sans-serif 12";
        icons = true;
        margin = 16;
        outer-margin = 24;
        padding = 8;
        default-timeout = 10000;
        on-button-left = "invoke-default-action";
        on-button-middle = "none";
        on-button-right = "dismiss";
        on-touch = "dismiss";
        on-notify = "none";
      };
    };

    udiskie = {
      automount = false;
      enable = true;
      notify = true;
      tray = "always";
    };

    blueman-applet.enable = true;

    gpg-agent.pinentry.package = lib.mkIf config.services.gpg-agent.enable pkgs.pinentry-qt;
  };

  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
  };

  systemd.user.services =
    lib.attrsets.mapAttrs
      (
        name:
        value@{ package, bin }:
        util.merge [
          # https://github.com/spikespaz/dotfiles/blob/odyssey/hm-modules/keepassxc.nix
          {
            Unit = {
              Description = package.meta.description;
              After = [ "graphical-session.target" ];
            };
            Service = {
              Type = "simple";
              KillMode = "process";
              ExecStart = lib.getExe' package bin;
              Restart = "on-failure";
              RestartSec = 5;
            };
            Install = {
              WantedBy = [ "graphical-session.target" ];
            };
          }
          (removeAttrs value [
            "package"
            "bin"
          ])
        ]
      )
      {
        swayosd = {
          package = pkgs.swayosd;
          bin = "swayosd-server";
        };
        keepassxc = {
          package = pkgs.keepassxc;
          bin = "keepassxc";
        };
      };
}
