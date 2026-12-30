{ pkgs, lib, channels, mkSessionUnit, ... }:

let
  somewm = channels.somewm.packages.${pkgs.stdenv.hostPlatform.system}.default;

  foot-auto = pkgs.writeShellScriptBin "foot-auto" ''
    ${pkgs.foot}/bin/footclient -N "$@" || exec ${pkgs.foot}/bin/foot "$@"
  '';
in {
  environment.systemPackages = with pkgs; [
    # Compositor and session
    wayland somewm swayidle xdg-utils
    # Desktop utilities
    foot foot-auto wl-clipboard pwvucontrol
    # Screenshots
    grim slurp swappy
    # Display management
    wl-gammactl wlr-randr wdisplays nwg-displays
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    XDG_CURRENT_DESKTOP = "somewm:X-NIXOS-SYSTEMD-AWARE";
  };


  # Run legacy X11 applications under Wayland
  programs.xwayland.enable = true;
  # Enable IPC for desktop services, notifications and portalsp
  services.dbus.enable = true;

  services.displayManager = {
    sessionPackages = [ somewm ];
    regreet = {
      enable = true;
      theme.name = "Adwaita-dark";
      settings = {
        # Warning: This can assume wrong type of session.
        skip_selection = true;
        GTK.application_prefer_dark_theme = true;
        background = {
          path = ../../files/wallpapers/default.jpg;
          fit = "Cover";
        };
      };
    };
  };

  programs.uwsm = {
    enable = true;
    waylandCompositors = lib.mkForce {
      somewm = {
        prettyName = "somewm";
        comment = "SomeWM managed by UWSM";
        binPath = "${somewm}/bin/somewm";
        extraArgs = ["-s" "${pkgs.writeShellScript "uwsm-finalize" ''
          exec ${pkgs.uwsm}/bin/uwsm finalize
        ''}"];
      };
    };
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config.common.default = [ "wlr" "gtk" ];
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  systemd.user.services = {
    foot-server    = mkSessionUnit "Foot terminal server"  "${pkgs.foot}/bin/foot --server";
    nm-applet      = mkSessionUnit "NetworkManager applet" "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator";
    swaybg         = mkSessionUnit "Desktop wallpaper"     "${pkgs.swaybg}/bin/swaybg -i ${../../files/wallpapers/default.jpg} -m fill";
  };
}
