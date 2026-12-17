{
  description = "The abc conjecture stated in Lean 4 against Mathlib";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    leankeel.url = "github:conao3/rust-leankeel/a5815bf6a1432902444e14514e26b9421ea0a1f0";
    leankeel.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      imports = [ inputs.treefmt-nix.flakeModule ];

      perSystem =
        { pkgs, system, ... }:
        let
          # Mathlib's cached oleans require the Lean build pinned by lean-toolchain.
          adapter = pkgs.writeShellScript "leankeel-adapter" ''
            exec ${pkgs.elan}/bin/lean --run ${inputs.leankeel}/native/Main.lean
          '';
          leankeel = inputs.leankeel.packages.${system}.default.overrideAttrs (_: {
            postInstall = ''
              wrapProgram $out/bin/leankeel --set LEANKEEL_ADAPTER ${adapter}
            '';
          });
        in
        {
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              elan
              gcc
              git
              gnumake
              leankeel
            ];
          };

          treefmt.programs.nixfmt.enable = true;
        };
    };
}
