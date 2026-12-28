{ pkgs, lib, mkSessionUnit, ... }:

let
  inherit (lib) getExe;

  lock = pkgs.writeShellScriptBin "lock" ''
    exec ${pkgs.swaylock}/bin/swaylock -f -F -r -c 1e1e2e
  '';
  swayidleSession = pkgs.writeShellScript "swayidle-session" ''
    exec ${pkgs.swayidle}/bin/swayidle -w timeout 600 "${getExe lock}" before-sleep "${getExe lock}"
  '';
in {
  environment.systemPackages = [ pkgs.swaylock lock ];

  security.pam.services.swaylock = {};

  systemd.user.services = {
    swayidle = mkSessionUnit "Wayland idle manager" swayidleSession;
  };
}
