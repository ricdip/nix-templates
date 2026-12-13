{
  description = "Nix templates for development environments";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          let
            pkgs = import nixpkgs { inherit system; };
          in
          f system pkgs
        );
    in
    {
      inherit systems;
      lib = forAllSystems (
        system: pkgs: {
          mkJavaShell = import ./lib/java-base-shell.nix { inherit pkgs; };
        }
      );
      # dev shell for working on this repo
      devShells = forAllSystems (
        system: pkgs: {
          default = pkgs.mkShell {
            packages = [
              pkgs.fd # simple, fast and user-friendly alternative to find
              pkgs.nixfmt-rfc-style # official formatter for Nix code
              pkgs.just # handy way to save and run project-specific commands
            ];
          };
        }
      );
      templates = {
        ## development environments
        # nix flake init -t .#java
        java = {
          path = ./java;
          description = "Java development environment";
        };
        # nix flake init -t .#java-spring
        java-spring = {
          path = ./java-spring;
          description = "Java development environment with Spring Boot";
        };
        # nix flake init -t .#system
        system = {
          path = ./system;
          description = "C/C++/NASM user-space development environment";
        };
        # nix flake init -t .#kernel
        kernel = {
          path = ./kernel;
          description = "C/C++/NASM kernel-space development environment";
        };
        # nix flake init -t .#python-poetry
        python-poetry = {
          path = ./python-poetry;
          description = "Python development environment with poetry";
        };
        # nix flake init -t .#python-uv
        python-uv = {
          path = ./python-uv;
          description = "Python development environment with uv";
        };
        # nix flake init -t .#go
        go = {
          path = ./go;
          description = "Go development environment";
        };
        # nix flake init -t .#rust
        rust = {
          path = ./rust;
          description = "Rust development environment";
        };
        # nix flake init -t .#zig
        zig = {
          path = ./zig;
          description = "Zig development environment";
        };
        # nix flake init -t .#nodejs
        nodejs = {
          path = ./nodejs;
          description = "NodeJS development environment";
        };
        # nix flake init -t .#latex
        latex = {
          path = ./latex;
          description = "LaTex environment";
        };
        ## workspace environments
        # nix flake init -t .#workspace-claude
        workspace-claude = {
          path = ./workspace-claude;
          description = "Workspace directory initialization with everything needed to run Claude Code inside a Docker container";
        };
        # nix flake init -t .#workspace-opencode
        workspace-opencode = {
          path = ./workspace-opencode;
          description = "Workspace directory initialization with everything needed to run opencode inside a Docker container";
        };
      };
    };
}
