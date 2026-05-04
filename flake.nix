{
  description = "Build and development environment for blockchain-foundations";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      perSystem =
        { pkgs, ... }:
        let
          texlive = pkgs.texlive.combine {
            inherit (pkgs.texlive)
              algorithmicx
              algorithms
              bibtex
              collection-fontsrecommended
              collection-latexextra
              collection-latexrecommended
              collection-pictures
              glossaries
              glossaries-extra
              latex-bin
              scheme-small
              thmtools
              xetex
              ;
          };

          python = pkgs.python3.withPackages (pythonPackages: [
            pythonPackages.matplotlib
            pythonPackages.numpy
            pythonPackages.scipy
          ]);
        in
        {
          packages.default = pkgs.stdenvNoCC.mkDerivation {
            pname = "blockchain-foundations";
            version = "0.1.0";

            src = ./.;

            nativeBuildInputs = [
              pkgs.gnumake
              texlive
            ];

            installPhase = ''
              runHook preInstall
              install -Dm0644 blockchain-foundations.pdf "$out/blockchain-foundations.pdf"
              runHook postInstall
            '';
          };

          devShells.default = pkgs.mkShellNoCC {
            packages = [
              pkgs.gnumake
              pkgs.typos
              python
              texlive
            ];

            shellHook = ''
              echo "LaTeX dev shell: run 'make' to build blockchain-foundations.pdf."
            '';
          };

          formatter = pkgs.nixfmt;
        };
    };
}
