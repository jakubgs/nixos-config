{ ... }:

{
  services.jellyfin = {
    enable = true;
    openFirewall = false;
  };

  users.users.jellyfin.extraGroups = [ "jakubgs" ];

  systemd.services.jellyfin.serviceConfig = {
    ReadOnlyPaths = [ "/mnt/torrent" ];
    RequiresMountsFor = [ "/mnt/torrent" ];
  };

  # Allow Jellyfin connections through WireGuard.
  networking.firewall.interfaces."zt*".allowedTCPPorts = [
    8096
  ];
}
