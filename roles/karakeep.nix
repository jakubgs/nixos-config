{ pkgs, config, lib, ... }:

let
  inherit (lib) concatMapStringsSep;
in {
  options.karakeep = {
    enable = lib.mkOption { default = true; };
    port   = lib.mkOption { default = 8080; };
    domain = lib.mkOption { default = "notes.magi.blue"; };
    sans   = lib.mkOption { default = [ "notes.magi.blue" "notes.jgs.pw" ]; };
  };

  config = let
    cfg = config.karakeep;
  in lib.mkIf cfg.enable {
    services.karakeep = {
      enable = true;
      meilisearch.enable = true;
      extraEnvironment = {
        PORT = toString cfg.port;
        DISABLE_SIGNUPS = "true";
        DISABLE_NEW_RELEASE_CHECK = "true";
        NEXTAUTH_URL = "https://${cfg.domain}";
        AUTH_TRUSTED_ORIGINS = concatMapStringsSep "," (san: "https://${san}") cfg.sans;
      };
      # Fix for: Cannot find package 'pdfjs-dist'
      package = pkgs.karakeep.overrideAttrs (old: {
        postFixup = builtins.replaceStrings [ ",pdfjs-dist" ] [ "" ] old.postFixup;
      });
    };

    # Missing GraphicsMagick and Ghostscript for PDF thumbnail generation.
    systemd.services.karakeep-workers.path = with pkgs; [
      graphicsmagick ghostscript
    ];

    # LetsEncrypt
    security.acme = {
      defaults.email = "jakub@gsokolowski.pl";
      acceptTerms = true;
    };

    # Public Website
    services.nginx = {
      enable = true;
      recommendedProxySettings = true;
      virtualHosts = {
        "${cfg.domain}" = {
          forceSSL = true;
          enableACME = true;
          serverAliases = cfg.sans;
          locations."/" = {
            proxyPass = "http://127.0.0.1:${toString cfg.port}/";
          };
        };
      };
    };

    # Firewall
    networking.firewall.allowedTCPPorts = [ 80 443 ];

    # Landing page link
    services.landing = {
      proxyServices = [{
        name = "/karakeep/";
        title = "Karakeep";
        value = {
          return = "302 http://${cfg.domain}/";
        };
      }];
    };
  };
}
