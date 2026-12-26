{
  description = "Composable project dev shells";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];

      # Order used when joining block names: e.g. "python-docker".
      blockOrder = [
        "typescript"
        "angular"
        "python"
        "rust"
        "devops"
        "docker"
      ];

      # Every non-empty subset of blocks, in canonical order.
      subsets =
        builtins.foldl'
          (acc: name: acc ++ map (set: set ++ [ name ]) acc)
          [ [ ] ]
          blockOrder;

      combinations = builtins.filter (set: set != [ ]) subsets;

      shellName = set: builtins.concatStringsSep "-" set;

      mkShell = pkgs: set:
        pkgs.mkShell {
          packages = nixpkgs.lib.unique (
            builtins.concatLists (
              map (name: import (./blocks + "/${name}.nix") { inherit pkgs; }) set
            )
          );
        };
    in {
      devShells = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        nixpkgs.lib.listToAttrs (
          map (set: {
            name = shellName set;
            value = mkShell pkgs set;
          }) combinations
        )
      );
    };
}
