{
  description = "Development shell for the Coral project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };

        python = pkgs.python312;
        pythonEnv = python.buildEnv.override {
          extraLibs = [
            pkgs.python312Packages.pip
            pkgs.python312Packages.setuptools
            pkgs.python312Packages.wheel
            pkgs.python312Packages.fastapi
            pkgs.python312Packages.uvicorn
            pkgs.python312Packages.jinja2
            pkgs.python312Packages.aiosqlite
            pkgs.python312Packages.httpx
            pkgs.python312Packages."python-multipart"
            pkgs.python312Packages.pytest
            pkgs.python312Packages."pytest-asyncio"
            pkgs.python312Packages.flake8
            pkgs.python312Packages.black
            pkgs.python312Packages.build
            pkgs.python312Packages.twine
            pkgs.python312Packages.mkdocs
            pkgs.python312Packages."mkdocs-material"
          ]
          ++ pkgs.lib.optionals pkgs.stdenv.isDarwin [
            pkgs.python312Packages.rumps
          ];
          ignoreCollisions = true;
        };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pythonEnv
            pkgs.git
            pkgs.tmux
            pkgs.sqlite
            pkgs.nodejs
          ];

          shellHook = ''
            export PYTHONPATH="$PWD/src''${PYTHONPATH:+:$PYTHONPATH}"

            if [ -f .venv/bin/activate ]; then
              . .venv/bin/activate
              echo "Coral dev shell ready (activated .venv)."
            else
              echo "Coral dev shell ready."
              echo "Optional editable install: python -m venv .venv && . .venv/bin/activate && pip install -e .[dev] pytest-asyncio mkdocs-material"
            fi
          '';
        };
      }
    );
}
