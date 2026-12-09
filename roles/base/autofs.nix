{ config, lib, pkgs, ... }:

let
  hostShares = {
    "arael" =   [ "git" "data" "music" "photos" "torrent" ];
    "bardiel" = [ "git" "data" "music" "photos" "torrent" ];
    "gaghiel" = [ "git" "data" "music" "photos" "torrent" ];
    "sachiel" = [ "git" "data" "music" "photos" "torrent" ];
    "leliel" =  [ "git" "data" "music" "photos" ];
  };

  defaultNfsOptions = "vers=4.2,async,hard,ac,rsize=1048576,wsize=1048576";
  genNfsShare = host: paths:
    lib.concatStringsSep "\n" (
      map (p: "${p} -fstype=nfs,${defaultNfsOptions} ${host}.magi.vpn:/mnt/${p}") paths
    );

  defaultCifsOptions = "uid=1000,gid=1000,rw,credentials=${config.age.secrets."service/samba/credentials".path}";
  genCifsShare = host: paths:
    lib.concatStringsSep "\n" (
      map (p: "${p} -fstype=cifs,${defaultCifsOptions} ://${host}.magi.vpn/${p}") paths
    );

  genShareConfigFile = host: shares: genFunc:
    pkgs.writeText "autofs-${host}" (genFunc host shares);
in {
  age.secrets."service/samba/credentials" = {
    file = ../../secrets/service/samba/credentials.age;
  };

  environment.systemPackages = with pkgs; [ cifs-utils ];

  services.autofs = {
    enable = true;
    debug = false;
    timeout = 60;
    autoMaster =
      lib.concatStrings (lib.mapAttrsToList (host: shares: ''
        /nfs/${host}  ${genShareConfigFile host shares genNfsShare}  --timeout 3
      '') hostShares) +
      lib.concatStrings (lib.mapAttrsToList (host: shares: ''
        /cifs/${host} ${genShareConfigFile host shares genCifsShare} --timeout 3
      '') hostShares);
  };
}
