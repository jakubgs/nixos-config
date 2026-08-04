{
  description = "NixOS configuration for my personal hosts.";

  inputs = {
    nixpkgs.url  = "github:NixOS/nixpkgs/nixos-26.11";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    hardware.url = "github:NixOS/nixos-hardware/master";
    determinate = {
      url = "github:DeterminateSystems/determinate/v3.22.5";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    comin = {
      url = "github:nlewo/comin/v0.14.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url   = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.darwin.follows = "";
      inputs.home-manager.follows = "";
    };
    somewm = {
      url = "github:trip-zip/somewm/v1.4.7";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nimbus-eth1 = {
      url = "git+https://github.com/status-im/nimbus-eth1?submodules=1&ref=refs/tags/v0.4.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nimbus-eth2 = {
      url = "git+https://github.com/status-im/nimbus-eth2?submodules=1&ref=stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self, nixpkgs, unstable, hardware, comin, disko, determinate,
    nixos-generators, agenix, somewm, nimbus-eth1, nimbus-eth2
  }:
    let
      # To generate host configurations for all hosts.
      hostnames = builtins.attrNames (builtins.readDir ./hosts);
      # Some hosts are ARM64.
      systemForHost = hostname:
        if builtins.elem hostname ["arael" "gaghiel" "leliel" "sachiel" "shamshel" "israfel" "iruel"]
        then "aarch64-linux" else "x86_64-linux";
    in {
      # Systems
      nixosConfigurations = builtins.listToAttrs (builtins.map (hostname: {
        name = hostname;
        value = nixpkgs.lib.nixosSystem {
          system = systemForHost hostname;
          # Allow access to all channels from inputs in modules.
          specialArgs = {
            unstablePkgs = import unstable {
              system = systemForHost hostname;
              config.allowUnfree = true;
            };
            channels = { inherit nixpkgs unstable hardware agenix somewm; };
          };
          modules = [
            agenix.nixosModules.default
            comin.nixosModules.comin
            determinate.nixosModules.default
            disko.nixosModules.disko
            nimbus-eth1.nixosModules.default
            nimbus-eth2.nixosModules.default
            nixos-generators.nixosModules.all-formats
            ./hosts/${hostname}/configuration.nix
            ({...}: { networking.hostName = hostname; })
          ];
        };
      }) hostnames);
    };
}
