{ pkgs ? import <nixpkgs> { } }:

pkgs.buildGoModule rec {
  pname = "go-ethereum";
  version = "1.17.12";

  src = pkgs.fetchFromGitHub {
    owner = "ethereum";
    repo = pname;
    rev = "v${version}";
    sha256 = "sha256-NuOasPNJNLA3wi6seJtY9vwOxCTDlrbRZvcsRi0lHes=";
  };

  proxyVendor = true;
  vendorHash = "sha256-cl9ic7mBLDKipaJ9/BNO0W+RC+Lr0MD2yD3+/9CPASA=";

  ldflags = ["-s" "-w"];

  doCheck = false;

  subPackages = [ "cmd/geth" ];

  meta = with pkgs.lib; {
    description = "Official golang implementation of the Ethereum protocol";
    homepage = "https://geth.ethereum.org/";
    license = with licenses; [lgpl3Plus gpl3Plus];
    mainProgram = "geth";
    platforms = ["x86_64-linux" "aarch64-linux"];
  };
}
