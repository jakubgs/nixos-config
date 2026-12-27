{ pkgs, wrapWithFlags, ... }:

{
  imports = [
    ./audio.nix
    ./bluetooth.nix
    ./clipmenu.nix
    ./dnsmasq.nix
    ./docker.nix
    ./docs.nix
    ./fonts.nix
    ./themes.nix
    ./terminal.nix
    ./keyboard.nix
    ./mime.nix
    ./music.nix
    ./network.nix
    ./physlock.nix
    ./wayland.nix
    ./yubikey.nix
  ];

  # Accept unfree licenses
  nixpkgs.config.allowUnfree = true;

  # System packages
  environment.systemPackages = with pkgs; [
    # Console
    rofi w3m
    # Network
    networkmanagerapplet
    # System
    gparted
    # Audio
    pavucontrol pamix
    # Screen
    swappy brightnessctl
    # Security
    cryptsetup
    # Phone
    go-mtpfs
  ];

  # User packages
  users.users.jakubgs.packages = with pkgs; [
    thunar swaybg grim flameshot
    # Browsers
    (wrapWithFlags brave ["--force-device-scale-factor=1.30"])
    # Documents
    evince foliate
    # Images
    (wrapWithFlags qimgv ["-platform" "wayland"])
    feh gimp exiftool
    # Video
    mpv yt-dlp ffmpeg
    # Audio
    vorbis-tools mpg123 soundconverter pulsemixer
    # Communication
    (wrapWithFlags discord ["--disable-logging"])
    # Torrent
    transmission-remote-gtk
    # Coding
    zeal
  ];

  # Fix Evolution startup errors
  services.gnome.evolution-data-server.enable = true;

  # Fix Gnome Apps that require dconf
  programs.dconf.enable = true;

  # Necessary for go-mtpfs
  programs.fuse = {
    enable = true;
    userAllowOther = true;
  };
  systemd.tmpfiles.rules = [
    "L+ /bin/fusermount - - - - /run/wrappers/bin/fusermount3"
  ];
}
