# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 RS-Key contributors

{
  description = "RS-Key SDK for TypeScript";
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
    flake-utils.lib.eachSystem [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ] (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        inherit (pkgs) lib;
        manifest = builtins.fromJSON (builtins.readFile ./package.json);
        nodejs = pkgs.nodejs_24;
        sdk = pkgs.buildNpmPackage {
          pname = "typescript-rs-key-sdk";
          inherit nodejs;
          inherit (manifest) version;
          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./package.json
              ./package-lock.json
              ./tsconfig.json
              ./src
              ./tests
              ./contracts
              ./examples
              ./README.md
              ./LICENSE
              ./NOTICE
            ];
          };
          npmDeps = pkgs.importNpmLock { npmRoot = ./.; };
          npmConfigHook = pkgs.importNpmLock.npmConfigHook;
          outputs = [
            "out"
            "dist"
          ];
          doCheck = true;
          checkPhase = ''
            runHook preCheck
            (cd contracts && sha256sum -c SHA256SUMS)
            npm run format:check
            node --test tests/*.mjs
            runHook postCheck
          '';
          installPhase = ''
            runHook preInstall
            module="$out/lib/node_modules/${manifest.name}"
            mkdir -p "$module" "$dist"
            archive=$(npm pack --offline --ignore-scripts --silent --pack-destination "$dist")
            tar -xzf "$dist/$archive" --strip-components=1 -C "$module"
            runHook postInstall
          '';
          meta = {
            inherit (manifest) description;
            license = lib.licenses.agpl3Only;
          };
        };
      in
      {
        packages = {
          default = sdk;
          typescript-rs-key-sdk = sdk;
        };
        checks.typescript-rs-key-sdk = sdk;
        devShells.default = pkgs.mkShell { packages = [ nodejs ]; };
        formatter = pkgs.nixfmt;
      }
    );
}
