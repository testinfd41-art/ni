{ config
, lib
, pkgs
, ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "dope-nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";

  nixpkgs.config.allowUnfree = true;
  services.displayManager.ly.enable = true;
  programs.niri.enable = true;

  zramSwap = {
    enable = true;
    priority = 100;
    algorithm = "lz4";
    memoryPercent = 75;
  };

  users.users.chris = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    packages = with pkgs; [
      tree
    ];
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  hardware.bluetooth.enable = false;
  hardware.graphics.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  hardware.i2c.enable = true;
  hardware.i2c.group = "i2c";
  programs.nix-ld.enable = true;

  services.pipewire.wireplumber.extraConfig."disable-microphones" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          {
            "node.name" = "alsa_input.pci-0000_03_00.6.HiFi__Mic1__source";
          }
        ];
        actions = {
          update-props = {
            "node.disabled" = true;
          };
        };
      }
      {
        matches = [
          {
            "node.name" = "alsa_input.pci-0000_03_00.6.HiFi__Mic2__source";
          }
        ];
        actions = {
          update-props = {
            "node.disabled" = true;
          };
        };
      }
    ];
  };


  security = {
    polkit.enable = true;
    rtkit.enable = true;
  };


  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-gnome xdg-desktop-portal-gtk ];
    config.niri = {
      default = [ "gnome" "gtk" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "gnome" ];
    };
  };

  environment.sessionVariables.QT_QPA_PLATFORMTHEME = "xdgdesktopportal";


  environment.systemPackages = with pkgs; [
    neovim
    git
    foot
    btop
    htop
    yazi
    fastfetch
    pulseaudio
    pavucontrol
    libnotify
    libva-utils
    mpv
    brightnessctl
    papirus-icon-theme
    xwayland-satellite
    ffmpegthumbnailer
    ddcutil
    playerctl
    imagemagick
    nvd
    unzip
    wl-clipboard
    ffmpeg
    pdfarranger
    zenity
    librewolf
    brave-origin
    kitty
    emacs-all-the-icons-fonts
    xdg-utils
    kdlfmt
    stylua
    qimgv
    kdePackages.okular
    telegram-desktop
    keepassxc
    foliate
    compsize
    slurp
    noctalia
    nautilus
  ];

  programs.localsend.enable = true;

  fileSystems = {
    "/".options = [ "compress=zstd" ];
    "/home".options = [ "compress=zstd" ];
    "/nix".options = [
      "compress=zstd"
      "noatime"
    ];
  };

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    cantarell-fonts
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = "26.05";
}
