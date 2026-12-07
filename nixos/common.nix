# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, ... }:


{

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;

  # Enable common container config files in /etc/containers
  virtualisation.containers.enable = true;
  virtualisation = {
    podman = {
      enable = true;

      # Create a `docker` alias for podman, to use it as a drop-in replacement
      dockerCompat = true;

      # Required for containers under podman-compose to be able to talk to each other.
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  systemd = {
    user.services.polkit-gnome-authentication-agent-1 = {
      description = "polkit-gnome-authentication-agent-1";
      wantedBy = [ "graphical-session.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart =
          "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
        TimeoutStopSec = 10;
      };
    };
  };

  hardware.rtl-sdr.enable = true;

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.fwupd.enable = true;

  #boot.kernelModules = ["uinput"]
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Monthly cleanup of old generations and unused store paths
  nix.gc = {
    automatic = true;
    dates = "monthly";
    persistent = true;
    options = "--delete-older-than 30d";
  };

  # Weekly upgrade from channels; applied on next reboot
  system.autoUpgrade = {
    enable = true;
    dates = "weekly";
    persistent = true;
    operation = "boot";
    allowReboot = false;
  };

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Stockholm";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "sv_SE.UTF-8";
    LC_IDENTIFICATION = "sv_SE.UTF-8";
    LC_MEASUREMENT = "sv_SE.UTF-8";
    LC_MONETARY = "sv_SE.UTF-8";
    LC_NAME = "sv_SE.UTF-8";
    LC_NUMERIC = "sv_SE.UTF-8";
    LC_PAPER = "sv_SE.UTF-8";
    LC_TELEPHONE = "sv_SE.UTF-8";
    LC_TIME = "sv_SE.UTF-8";
  };

  services.resolved.enable = true;
  services.netbird.enable = true;

  security.polkit.enable = true;
  #services.udev.extraRules = ''
    #KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{serial}=="*vial:f64c2b3c*", MODE="0660", GROUP="100", TAG+="uaccess", TAG+="udev-acl"
    #ACTION=="change", SUBSYSTEM=="drm", ENV{HOTPLUG}=="1", RUN+="/run/current-system/sw/bin/xrandr --output DP-1 --auto --to-right; /run/current-system/sw/bin/xrandr --output DP-1 --scale 2x2"
  #'';

  # rtkit is optional but recommended
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.udev.packages = [ pkgs.brightnessctl ];

  services.udev.extraRules = ''
    ACTION=="change", SUBSYSTEM=="drm", ENV{HOTPLUG}=="1", RUN+="${pkgs.libnotify}/bin/notify-send --urgency=low -t 5000 'Graphics update' 'VGA plugged in'"
  '';

  services.pipewire.wireplumber.extraConfig.bluetoothEnhancements = {
    "monitor.bluez.properties" = {
        "bluez5.enable-sbc-xq" = true;
        "bluez5.enable-msbc" = true;
        "bluez5.enable-hw-volume" = true;
        "bluez5.roles" = [ "hsp_hs" "hsp_ag" "hfp_hf" "hfp_ag" ];
    };
  };

  # Configure WM
  services = {
    xserver = {
      # Layouts: US and Swedish; Alt+Space switches between them
      xkb.layout = "us,se";
      xkb.variant = "";
      xkb.options = "grp:alt_space_toggle";
      enable = true;
      desktopManager = {
        xterm.enable = false;
        xfce = {
          enable = true;
          noDesktop = true;
          enableXfwm = false;
        };
      };
      windowManager.i3 = {
        enable = true;
        extraPackages = with pkgs; [
          dmenu
          i3status
	        i3lock
	        i3blocks
        ];
      };
      displayManager.lightdm.greeters.mini = {
        enable = true;
        user = "oskar";
        extraConfig = ''
          [greeter]
          show-password-label = false
          invalid-password-text = Nope
          show-input-cursor = true
          show-sys-info = true
          [greeter-theme]
          background-image = ""
          window-color = "#ff4f4d"
          border-color = "#ff4f4d"
          background-color = "#c0d1b1"
        '';
      };
    };
  };
  
  services.displayManager.defaultSession = "none+i3";

  
  services.gnome.gnome-keyring.enable = true;
  #.gnome.gvfs.enable = true;
  programs.dconf.enable = true;

  # Desktop portal: lets apps read the dark-mode preference outside GNOME
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = "gtk";
  };
  programs.thunar.enable = true;

  # fonts
  fonts.packages = with pkgs; [
  noto-fonts
  noto-fonts-color-emoji
  liberation_ttf
  fira-code
  fira-code-symbols
  mplus-outline-fonts.githubRelease
  dina-font
  proggyfonts
  iosevka
  nerd-fonts.symbols-only # "Symbols Nerd Font", used by the i3 bar
];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.oskar = {
    isNormalUser = true;
    description = "Oskar Lundstrom";
    extraGroups = ["plugdev" "networkmanager" "dialout" "wheel" "video"];
    packages = with pkgs; [
      brave
      xarchiver
    ];
  };
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  # Move pre-existing files (e.g. default ~/.bashrc) aside instead of failing
  home-manager.backupFileExtension = "hm-backup";
  home-manager.users.oskar = { pkgs, ... }: {
    imports = [ ./home.nix ]; # Ensure this file exists or adapt to your setup

    #programs.bash.enable = true;
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      # x11.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 16;
    };
    
    # Dark mode by default; `darkmode` (scripts/darkmode) switches live.
    # GTK theme here is the baseline; xsettingsd overrides it at runtime.
    gtk = {
      enable = true;
      theme = {
        package = pkgs.flat-remix-gtk;
        name = "Flat-Remix-GTK-Grey-Darkest";
      };
      iconTheme = {
        package = pkgs.adwaita-icon-theme;
        name = "Adwaita";
      };
      font = {
        name = "Sans";
        size = 11;
      };
    };

    # Scripts: darkmode toggle and i3 key binding list
    home.packages = [
      (pkgs.writeShellApplication {
        name = "darkmode";
        runtimeInputs = with pkgs; [ dconf procps xsettingsd ];
        text = ''
          DARK_GTK="Flat-Remix-GTK-Grey-Darkest"
          LIGHT_GTK="Flat-Remix-GTK-Grey-Light"
          ICON_THEME="Adwaita"
        '' + builtins.readFile ../scripts/darkmode;
      })
      (pkgs.writeShellApplication {
        name = "i3-keys";
        runtimeInputs = with pkgs; [ gawk gnugrep gnused rofi ];
        text = builtins.readFile ../scripts/i3-keys;
      })
    ];

    qt = {
      enable = true;
      platformTheme.name = "adwaita";
      style.name = "adwaita-dark";
    };

    home.stateVersion = "26.05";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;


  # LIBVIRT
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
programs.steam = {
  enable = true;
};


  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    pipewire.jack # pw-jack: run JACK apps on PipeWire (pw-jack <app>)
    rpi-imager
    talosctl
    argocd
    kubectl
    qemu
    xclip
    clipmenu
    obsidian
    screen
    firefox
    dunst
    mpd
    wezterm
    bitwarden-desktop

    # i3
    networkmanagerapplet
    brightnessctl
    pasystray
    picom
    polkit_gnome
    rofi
    vim
    unrar
    pstree

    gh
    inotify-tools
    bash-completion
    xauth
    pandoc
    texliveConTeXt
    pkg-config
    hdparm
    usbutils
    git
    speedtest-cli

    ncurses

    # crosstool deps
    help2man
    autoconf
    libtool
    bison
    gnum4
    # autoconf dep
    automake

    dive # look into docker image layers
    podman-tui # status of containers in the terminal
    #docker-compose # start group of containers for dev
    #podman-compose # start group of containers for dev

    flex
    nmap
    lsof
    file
    tree
    mupdf
    fish
    gnumake
    gcc
    wget
    rust-analyzer
    zip
    unzip
    tree-sitter
    nodejs
    tmux
    zellij
    python3
    esptool
    atlauncher

	sdrpp

    bottom
    lm_sensors


    # Graphical environment
    flameshot
    peek
    xrandr
    feh
    setxkbmap
    xkb-switch # keyboard layout indicator in the i3 bar
    libnotify
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = false;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;


}
