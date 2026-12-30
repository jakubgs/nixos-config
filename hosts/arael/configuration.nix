{ pkgs, ... }:

{
  imports = [
    ./disko-config.nix
    ./hardware-configuration.nix
    ../../roles/base
    ../../roles/mikrotik.nix
    ../../roles/iperf.nix
    ../../roles/nfs.nix
    ../../roles/gossa.nix
    ../../roles/samba.nix
    ../../roles/syncthing.nix
    ../../roles/torrent.nix
    ../../roles/invidious.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader = {
    timeout = 5;
    efi.canTouchEfiVariables = true;
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    grub.enable = false;
  };

  # Lock kernel version.
  boot.kernelPackages = pkgs.linuxPackages_6_18;

  # Serial console or keyboard is not easily accessible.
  boot.zfs.requestEncryptionCredentials = false;

  # Limit memory usage of individual services.
  systemd.services.invidious.serviceConfig.MemoryMax = "400M";
  systemd.services.syncthing.serviceConfig.MemoryMax = "500M";
  systemd.services.netdata.serviceConfig.MemoryMax = "150M";
  # Performance tuning.
  systemd.services.transmission.serviceConfig = {
    CPUWeight = 200;
    Nice = -5;
    CPUAffinity = "4-7";
    MemoryLow = "512M";
  };

  networking = {
    hostId = "892cff1c";
    useDHCP = true;
  };

  # Enable WakeOnLan
  networking.interfaces.enP3p49s0.wakeOnLan = {
    enable = true;
    policy = [ "magic" ];
  };

  # Set your time zone.
  time.timeZone = "Europe/Warsaw";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "23.11"; # Did you read the comment?
}
