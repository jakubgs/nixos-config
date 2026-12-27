{ pkgs, ... }:

{
  nix.settings = {
    "download-buffer-size" = "268435456";
    "extra-experimental-features" = "flakes nix-command";
    "commit-lockfile-summary" = true;
    "debugger-on-trace" = true;
    "fallback" = true;
    "connect-timeout" = 3;
    "stalled-download-timeout" = 5;
    "download-attempts" = 2;
    "warn-dirty" = false;
    "substituters" = [
      "https://cache.nixos.org/"
      "http://bardiel.magi.vpn:5000/"
    ];
    "trusted-public-keys" = [
      "nix.magi.vpn:Q00cvekd+F+fSujdWFHEWwbkCAozwdaOve6pK/P3aFA="
    ];
  };

  # Lower priority of builds to not Disturb other processes.
  nix.daemonCPUSchedPolicy = "idle";
  nix.daemonIOSchedPriority = 7;

  # Nix Auto Garbage Collect.
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 15";
  };

  # Nix output formatter
  environment.systemPackages = with pkgs; [
    nil nix-output-monitor
  ];
}
