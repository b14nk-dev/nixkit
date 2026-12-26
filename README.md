# Setups

One Nix flake with small package blocks for project-local tooling via
[direnv](https://direnv.net/). No branches, no per-project `flake.nix`, and no
`node_modules/.bin` or `.venv/bin` tooling.

## How it works

- `blocks/<name>.nix` — package list for one language/tool area.
- `flake.nix` — exposes every combination of blocks as a dev shell.
- A project only needs a one-line `.envrc`.

The flake is used straight from `~/setups`, so there is one place to update
tools for all projects.

## Available blocks

| Block | Tools |
| --- | --- |
| `typescript` | `nodejs_latest`, `typescript`, `tsx`, `typescript-language-server`, `vscode-langservers-extracted`, `tailwindcss-language-server`, `prettier`, `eslint` |
| `angular` | `nodejs_latest`, `typescript`, `angular-language-server`, `vscode-langservers-extracted`, `tailwindcss-language-server`, `prettier`, `eslint` |
| `python` | `python3.withPackages` (with `requests`), `uv`, `pyright`, `ruff` |
| `rust` | `rustc`, `cargo`, `clippy`, `rustfmt`, `rust-analyzer` |
| `devops` | `bash-language-server`, `shellcheck`, `shfmt`, `hadolint`, `dockerfile-language-server`, `yaml-language-server`, `yamllint`, `marksman`, `taplo` |
| `docker` | `dockerfile-language-server`, `hadolint`, `docker-client`, `docker-compose`, `yaml-language-server`, `yamllint` |

`bash-language-server`, `shellcheck`, and `shfmt` are also installed globally in
Nixvim, so shell editing works without the `devops` block.

## Start a project

```bash
mkdir my-app
cd my-app
git init   # optional; gives language servers a project root

echo 'use flake "path:$HOME/setups#python"' > .envrc
direnv allow
nvim
```

Run commands from the shell as usual (`python script.py`, `node app.js`,
`uv run script.py`, etc.). Tools come from the dev shell on `PATH`.

## Combine blocks

Join block names with `-` in this order:

`typescript`, `angular`, `python`, `rust`, `devops`, `docker`

Examples:

| Project | `.envrc` |
| --- | --- |
| TypeScript / JavaScript | `use flake "path:$HOME/setups#typescript"` |
| TypeScript + Docker | `use flake "path:$HOME/setups#typescript-docker"` |
| Angular | `use flake "path:$HOME/setups#angular"` |
| Python | `use flake "path:$HOME/setups#python"` |
| Python + Docker | `use flake "path:$HOME/setups#python-docker"` |
| Rust | `use flake "path:$HOME/setups#rust"` |
| Rust + Docker | `use flake "path:$HOME/setups#rust-docker"` |
| Python + TypeScript | `use flake "path:$HOME/setups#typescript-python"` |
| Everything DevOps | `use flake "path:$HOME/setups#devops"` |
| All blocks | `use flake "path:$HOME/setups#typescript-angular-python-rust-devops-docker"` |

After editing `.envrc`, run `direnv allow` (or `direnv reload` if only block
contents changed). Remove a block by editing the `.envrc` name and running
`direnv reload`.

## Python with uv

### Single-file script (no `.venv`)

```python
# /// script
# requires-python = ">=3.12"
# dependencies = ["requests"]
# ///

import requests
print(requests.get("https://example.com").status_code)
```

```bash
uv run script.py
```

`uv` uses a cached ephemeral environment. Pyright falls back to the dev-shell
`python3` (which includes `requests`); add other libraries to
`blocks/python.nix` under `python3.withPackages` if you want Pyright to resolve
them for single-file scripts.

### Project with `.venv`

```bash
uv init my-project
cd my-project
uv add requests
uv sync
uv run main.py
```

`.venv/` and `uv.lock` are created. Pyright automatically chooses:

1. `$VIRTUAL_ENV/bin/python` if you activated a venv
2. `<project>/.venv/bin/python` if present
3. the dev-shell `python3` from `PATH`

`pyright` and `ruff` still come from the Nix dev shell. Add `.venv/` to the
project's `.gitignore`.

## Update tools

```bash
cd ~/setups
nix flake update
```

Then in any project run `direnv reload`. All projects pick up the new pinned
nixpkgs (including the latest `nodejs_latest`) on their next reload.

## Add a block

Create `blocks/<name>.nix`:

```nix
{ pkgs }:
[
  pkgs.some-tool
]
```

Then add `"<name>"` to `blockOrder` in `flake.nix`. Existing block files are
loaded automatically.

## Docker daemon on NixOS

The `docker` block provides CLI, LSP, and lint/format tooling. To run containers,
enable Docker on NixOS:

```nix
virtualisation.docker.enable = true;
users.users.b14nk.extraGroups = [ "docker" ];
```

Rebuild and log out/in for the group change.

## Notes

- Project dependencies can still use `npm`, `pnpm`, `uv`, `cargo`, etc.
  Language servers, linters, and formatters come from the Nix dev shell.
- Run `direnv allow` once per project after creating/editing `.envrc`.
- To delete a project, delete its directory and optionally run
  `nix-collect-garbage -d`.
