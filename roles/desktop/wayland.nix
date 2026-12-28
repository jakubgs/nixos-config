{ pkgs, config, channels, mkSessionUnit, ... }:

let
  somewm = channels.somewm.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  environment.systemPackages = with pkgs; [
    # Compositor and session
    wayland somewm swayidle xdg-utils
    # Desktop utilities
    foot wl-clipboard pwvucontrol
    # Screenshots
    grim slurp swappy
    # Display management
    wl-gammactl wlr-randr wdisplays nwg-displays
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    XDG_CURRENT_DESKTOP = "somewm:X-NIXOS-SYSTEMD-AWARE";
  };

  #services.displayManager.sddm = {
  #  enable = true;
  #  wayland.enable = true;
  #};
  services.displayManager.ly = {
    enable = true;
    x11Support = false;
    settings = {
      # NixOS's default xsession-wrapper runs X11-specific setup that breaks Wayland sessions.
      setup_cmd = "${config.services.displayManager.ly.package}/etc/setup.sh";
      clock = "%H:%M:%S";
      hide_borders = true;
      blank_box = true;
    };
  };

  programs.xwayland.enable = true;

  programs.uwsm = {
    enable = true;
    waylandCompositors.somewm = {
      prettyName = "somewm";
      comment = "somewm Wayland compositor managed by UWSM";
      binPath = "${somewm}/bin/somewm";
      extraArgs = [ "-s" "${pkgs.uwsm}/bin/uwsm finalize" ];
    };
  };

  services.dbus.enable = true;

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config.common.default = [ "wlr" "gtk" ];
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  systemd.user.services = {
    foot-server    = mkSessionUnit "Foot terminal server"  "${pkgs.foot}/bin/foot --server";
    nm-applet      = mkSessionUnit "NetworkManager applet" "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator";
    #blueman-applet = mkSessionUnit "Bluetooth applet"      "${pkgs.blueman}/bin/blueman-applet";
    swaybg         = mkSessionUnit "Desktop wallpaper"     "${pkgs.swaybg}/bin/swaybg -i ${../../files/wallpapers/default.jpg} -m fill";
  };
}
