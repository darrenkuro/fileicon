{
  description = "Manage custom file and folder icons on macOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }: let
    system = "aarch64-darwin";
    pkgs = nixpkgs.legacyPackages.${system};
    generated = pkgs.swiftpm2nix.helpers ./nix;
  in {
    packages.${system}.default = pkgs.swift.stdenv.mkDerivation {
      pname = "fileicon";
      version = "0.1.0";
      src = ./.;

      nativeBuildInputs = [ pkgs.swift pkgs.swiftPackages.swiftpm ];

      configurePhase = generated.configure;

      installPhase = ''
        binPath="$(swiftpmBinPath)"
        mkdir -p $out/bin
        cp $binPath/fileicon $out/bin/
      '';

      meta = {
        description = "Manage custom file and folder icons on macOS";
        license = pkgs.lib.licenses.mit;
        platforms = pkgs.lib.platforms.darwin;
        mainProgram = "fileicon";
      };
    };
  };
}
