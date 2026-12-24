{
  description = "The abc conjecture stated in Lean 4 against Mathlib";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    leankeel.url = "github:conao3/rust-leankeel";
    leankeel.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [ inputs.treefmt-nix.flakeModule ];

      perSystem =
        {
          lib,
          pkgs,
          ...
        }:
        let
          # Mathlib's cached oleans require the Lean build pinned by lean-toolchain.
          adapter = pkgs.writeShellScript "leankeel-adapter" ''
            exec ${pkgs.elan}/bin/lean --run ${inputs.leankeel}/native/Main.lean
          '';
          # Built from the locked source because upstream publishes no aarch64-linux package.
          # Upstream runs its own test suite, which needs the Nixpkgs Lean toolchain.
          leankeel = pkgs.rustPlatform.buildRustPackage {
            pname = "leankeel";
            version = (lib.importTOML "${inputs.leankeel}/Cargo.toml").package.version;
            src = inputs.leankeel;
            cargoLock.lockFile = "${inputs.leankeel}/Cargo.lock";
            nativeBuildInputs = [ pkgs.makeWrapper ];
            env.LEANFRAN_OFFLINE = "1";
            doCheck = false;
            postInstall = ''
              wrapProgram "$out/bin/leankeel" --set LEANKEEL_ADAPTER "${adapter}"
            '';
          };
        in
        {
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              elan
              gcc
              git
              gnumake
              leankeel
              lychee
            ];
          };

          # The Lake package source. The Lean build needs elan and the Mathlib cache, which the
          # Nix sandbox cannot download, so `make check` in the devShell builds and checks it.
          packages.default = pkgs.stdenvNoCC.mkDerivation {
            pname = "abcbound-source";
            version = (lib.importTOML ./lakefile.toml).version;
            src = lib.fileset.toSource {
              root = ./.;
              fileset = lib.fileset.unions [
                ./Abcbound.lean
                ./Abcbound
                ./Audit.lean
                ./LICENSE
                ./README.md
                ./Test.lean
                ./lake-manifest.json
                ./lakefile.toml
                ./lean-toolchain
              ];
            };
            dontConfigure = true;
            dontBuild = true;
            installPhase = ''
              runHook preInstall
              mkdir -p "$out"
              cp -r . "$out/"
              runHook postInstall
            '';
            meta = {
              description = "Lake package source of abcbound";
              homepage = "https://github.com/conao3/lean-abcbound";
              license = lib.licenses.asl20;
            };
          };

          treefmt.programs.nixfmt.enable = true;
        };
    };
}
