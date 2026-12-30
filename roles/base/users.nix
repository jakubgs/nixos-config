{ pkgs, lib, secret, ... }:

let
  inherit (lib) replaceStrings;
in {
  age.secrets."hosts/users/jakubgs/pass-hash" = {
    file = ../../secrets/hosts/users/jakubgs/pass-hash.age;
  };

  age.secrets."service/ssh/pubkeys-jakubgs" = {
    file = ../../secrets/service/ssh/pubkeys-jakubgs.age;
    owner = "jakubgs";
  };

  age.secrets."service/nixos-activation/key" = {
    file = ../../secrets/service/nixos-activation/key.age;
    owner = "jakubgs";
  };

  # Give extra permissions with Nix.
  nix.settings.trusted-users = [ "jakubgs" ];

  # Do not allow password changes.
  users.mutableUsers = false;

  users.groups.jakubgs = {
    gid = 1000;
    name = "jakubgs";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.jakubgs = {
    uid = 1000;
    createHome = true;
    isNormalUser = true;
    useDefaultShell = true;
    group = "jakubgs";
    hashedPasswordFile = secret "hosts/users/jakubgs/pass-hash";
    extraGroups = [
      "wheel" "audio" "dialout" "video" "disk"
      "adm" "tty" "systemd-journal" "docker"
      "networkmanager" "cdrom" "lp"
    ];
  };
  # %u lets sshd resolve user key files at runtime.
  services.openssh.authorizedKeysFiles = [
    (replaceStrings ["jakubgs"] ["%u"] (secret "service/ssh/pubkeys-jakubgs"))
  ];

  # allow of sudo without password
  security.sudo.wheelNeedsPassword = false;

  # Clone, copy, or fetch recent dotfiles
  system.userActivationScripts = {
    jakubgsDotfiles = let
      dotfilesSh = pkgs.replaceVarsWith {
        src = ../../files/scripts/dotfiles.sh;
        isExecutable = true;
        replacements = {
          sshKey = secret "service/nixos-activation/key";
          dotfilesUrl = "git@github.com:jakubgs/dotfiles.git";
          dotfilesBranch = "master";
          dotfilesFallback = pkgs.fetchFromGitHub {
            owner = "jakubgs";
            repo = "dotfiles";
            rev = "f6cb0fc8604d048bd6b428659732d7a4d2d590c3";
            hash = "sha256-8yq6gMA1bxfiMLwminZFLmiV5pW+CxLTYJxAF+V5rDY=";
          };
          shell = "${pkgs.bash}/bin/bash";
          inherit (pkgs) bash git openssh ncurses;
        };
      };
    in "${dotfilesSh}";
  };
}
