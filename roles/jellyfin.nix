{ config, lib, ... }:

{
  options.jellyfin = {
    port = lib.mkOption {
      description = "Default Jellyfin port.";
      default = 8096;
    };
  };

  config = let
    cfg = config.jellyfin;
  in {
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
      cfg.port
    ];

    services.landing = {
      proxyServices = [
        {
          name ="/jellyfin/";
          title = "Jellyfin";
          value = {
            proxyPass = "http://localhost:${toString cfg.port}";
            proxyWebsockets = true;
            extraConfig = ''
              proxy_redirect off;
              proxy_buffering off;
            '';
          };
        }
      ];
    };
  };
}
