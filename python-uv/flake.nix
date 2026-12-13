{
  description = "Python development environment with uv";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    base = {
      url = "github:ricdip/nix-templates";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      base,
      ...
    }:
    let
      systems = base.systems;
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          let
            pkgs = import nixpkgs { inherit system; };
            # Build a uv dev shell around a specific Nix-provided Python.
            # On NixOS uv cannot run the generic dynamically linked Python it would
            # download, so we point uv at the Nix interpreter and disable downloads.
            mkUvShell =
              python:
              pkgs.mkShell {
                packages = with pkgs; [
                  python # interpreter (provided by Nix: uv uses this instead of downloading its own)
                  # python3Packages.python-lsp-server # language server
                  # python3Packages.black # formatter

                  uv # an extremely fast Python package and project manager

                  # used C libraries (for numpy)
                  openblas
                  stdenv.cc.cc.lib
                  zlib

                  # utils
                  license-generator # CLI tool for generating license files
                  grex # a CLI tool for generating regular expressions from user-provided test cases
                  bitwise # terminal based bitwise calculator
                  just # a handy way to save and run project-specific commands
                  onefetch # CLI git information tool
                  scc # a very fast accurate code counter with complexity calculations
                ];

                shellHook = ''
                  # Use the Nix-provided interpreter and never download a managed one
                  export UV_PYTHON_PREFERENCE=only-system
                  export UV_PYTHON_DOWNLOADS=never
                  export UV_PYTHON=${python}/bin/python3
                  export LD_LIBRARY_PATH=${
                    pkgs.lib.makeLibraryPath [
                      pkgs.stdenv.cc.cc.lib
                      pkgs.openblas
                      pkgs.zlib
                    ]
                  }:$LD_LIBRARY_PATH

                  echo ""
                  echo "> uv"
                  uv --version
                  echo "> Python"
                  python3 --version
                  echo "- Use 'just uv-init' to initialize a uv environment"
                  echo ""
                  echo "***************************************"
                  echo "> Python dev environment with uv ready!"
                  echo "***************************************"
                  export PS1="$PS1 (python): "
                '';
              };
          in
          f pkgs mkUvShell
        );
    in
    {
      # nix develop .#py313 to use Python 3.13
      # nix develop to use the default Python
      devShells = forAllSystems (
        pkgs: mkUvShell: {
          py311 = mkUvShell pkgs.python311;
          py312 = mkUvShell pkgs.python312;
          py313 = mkUvShell pkgs.python313;

          default = mkUvShell pkgs.python3;
        }
      );
    };
}
