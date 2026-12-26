{ pkgs }:
[
  (pkgs.python3.withPackages (ps: with ps; [
    requests
    # add other Python libraries here
  ]))
  pkgs.uv
  pkgs.pyright
  pkgs.ruff
]
