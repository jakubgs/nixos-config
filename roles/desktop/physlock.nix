{ pkgs, mkSessionUnit, ... }:

let
  lock = pkgs.writeShellScript "lock" ''
    exec sudo -n ${pkgs.systemd}/bin/systemctl start physlock.service
  '';
  swayidleSession = pkgs.writeShellScript "swayidle-session" ''
    exec ${pkgs.swayidle}/bin/swayidle -w timeout 600 "${lock}"
  '';
in {
  # Lock other things too
  services.physlock = {
    enable = true;
    allowAnyUser = false;
    disableSysRq = false;
    muteKernelMessages = true;
    lockOn = {
      suspend = true;
      hibernate = true;
    };
  };

  environment.interactiveShellInit = "alias lock=${lock}";
  programs.zsh.interactiveShellInit = "alias lock=${lock}";

  # Allow systemctl start without password.
  security.sudo.extraRules = [
    { users = [ "jakubgs" ];
      commands = [
        { command = "${pkgs.systemd}/bin/systemctl start physlock.service";
          options = [ "NOPASSWD" ]; }
      ]; }
  ];

  systemd.user.services = {
    swayidle = mkSessionUnit "Wayland idle manager" swayidleSession;
  };
}
