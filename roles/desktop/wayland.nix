{ pkgs, channels, ... }:

let
  somewm = channels.somewm.packages.${pkgs.stdenv.hostPlatform.system}.default;
  somewmStartup = pkgs.writeShellScript "somewm-startup" ''
    ${pkgs.foot}/bin/foot --server &
    ${pkgs.networkmanagerapplet}/bin/nm-applet --indicator &
    ${pkgs.blueman}/bin/blueman-applet &
    ${pkgs.swaybg}/bin/swaybg -i ${../../files/wallpapers/default.jpg} -m fill &
    # WARNING: This needs to finish so it should not run in background.
    ${pkgs.uwsm}/bin/uwsm finalize
  '';
  swayidleSession = pkgs.writeShellScript "swayidle-session" ''
    exec ${pkgs.swayidle}/bin/swayidle -w \
      timeout 600 '${pkgs.swaylock}/bin/swaylock -f' \
      before-sleep '${pkgs.swaylock}/bin/swaylock -f'
  '';
  somewmUwsm = pkgs.writeShellScriptBin "somewm-uwsm" ''
    exec ${somewm}/bin/somewm -s ${somewmStartup}
  '';
in {
  environment.systemPackages = with pkgs; [
    grim slurp swappy foot somewm somewmUwsm swayidle swaylock pwvucontrol
    wl-clipboard wl-gammactl wlr-randr wdisplays nwg-displays wayland xdg-utils
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    XDG_CURRENT_DESKTOP = "somewm";
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  programs.xwayland.enable = true;

  programs.uwsm = {
    enable = true;
    waylandCompositors.somewm = {
      prettyName = "somewm";
      comment = "somewm Wayland compositor managed by UWSM";
      binPath = "${somewmUwsm}/bin/somewm-uwsm";
    };
  };

  systemd.user.services.swayidle = {
    description = "Wayland idle manager";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${swayidleSession}";
      Restart = "on-failure";
    };
  };

  services.dbus.enable = true;

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config.common.default = [ "wlr" "gtk" ];
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };
}
