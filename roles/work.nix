{ pkgs, unstablePkgs, lib, ... }:

# This file includes setup for things required for work

let
  # For details see: https://nixos.wiki/wiki/Python
  myPythonPkgs = _: with (pkgs.python3Packages); [
    ipython pip
    # Development
    setuptools requests retry yapf mohawk pyyaml jinja2
    # Devops
    boto3 wakeonlan gitpython pygithub python-hosts cloudflare
    (pkgs.callPackage ../pkgs/consul2.nix {})
    # Security
    pyopenssl cryptography passlib hvac
    # Databases
    elasticsearch elastic-transport psycopg2
    # Statistics
    matplotlib pandas seaborn
    # Misc
    sh backoff psutil
  ];
  myPython = pkgs.python3.withPackages myPythonPkgs;
in {
  imports = [
    ./netbird.nix
  ];

  # Packages required for work
  users.users.jakubgs.packages = with pkgs; [
    # DevOps
    mosh remmina
    (pkgs.callPackage ../pkgs/rootly-cli.nix {})
    # Development
    cachix attic-client gnumake gcc autoconf automake patchelf
    # LLM
    unstablePkgs.nono unstablePkgs.opencode
    # Security
    vault sops pwgen yubikey-manager openssl
    # Network
    mtr netcat websocat ngrok tcpdump whois inetutils
    # Cloud
    awscli2 s5cmd doctl google-cloud-sdk aliyun-cli hcloud
    # Ethereum
    (pkgs.callPackage ../pkgs/ethstaker-deposit-cli.nix {})
    # General dev
    git-filter-repo github-cli pkg-config shellcheck dos2unix
    # NodeJS dev
    nodejs_22 (yarn.override { nodejs = nodejs_22; })
    # Python dev
    myPython
    # Utils
    jsonnet appimage-run unixtools.xxd bvi binutils-unwrapped direnv
    # Docs
    mdbook go-grip
    # Communication
    weechat asciinema element-desktop telegram-desktop signal-desktop
  ];

  # For emergency use during DNS issues
  #networking.extraHosts = lib.readFile /home/jakubgs/statusim_hosts;

  # Search the work domain
  networking.search = [ "wg.internal" "vpn.develp.co" ];

  # Disable Garbage Collection
  nix.gc.automatic = lib.mkForce false;

  # Add Status cache to configured ones.
  nix.settings = {
    # Comment out while cache is unavailable.
    #extra-substituters = [
    #  "https://cache.nix.free.technology/public"
    #  "https://cache.nix.logos.co/public"
    #];
    #extra-trusted-public-keys = [
    #  "public:vAX6ZzpZzkgFEKPjf8r3Y3dSxrjZMu5+b1STWsvffeI="
    #  "public:l4HrXgL4nw246+LBh2SOJyhz64BoGegOYLheT/iIAPU="
    #];
  };
}
