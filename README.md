# Setups

Composable Nix dev shells + [direnv](https://direnv.net/) for project-local
Neovim language tooling.

Each branch is a **block**. Clone one branch as your project root, then
optionally clone other blocks into `.setups/<block>`; the project flake merges
them automatically. If `.setups/` does not exist, only the root block is used.

## Branches

| Branch | Project type | Tools provided by the block |
| --- | --- | --- |
| `typescript` | TypeScript / JavaScript | `nodejs_latest`, `typescript`, `tsx`, `typescript-language-server`, `vscode-langservers-extracted`, `tailwindcss-language-server`, `prettier`, `eslint` |
| `angular` | Angular | `nodejs_latest`, `typescript`, `angular-language-server`, `vscode-langservers-extracted`, `tailwindcss-language-server`, `prettier`, `eslint` |
| `python` | Python | `python3.withPackages` (with `requests`), `uv`, `pyright`, `ruff` |
| `rust` | Rust | `rustc`, `cargo`, `clippy`, `rustfmt`, `rust-analyzer` |
| `docker` | Docker add-on block | `dockerfile-language-server`, `hadolint`, `docker-client`, `docker-compose`, `yaml-language-server`, `yamllint` |
| `devops` | Shell / Docker / YAML / Markdown / TOML | `bash-language-server`, `shellcheck`, `shfmt`, `hadolint`, `dockerfile-language-server`, `yaml-language-server`, `yamllint`, `marksman`, `taplo` |

`bash-language-server`, `shellcheck`, and `shfmt` are also installed globally in
Nixvim, so shell editing works even without cloning the `devops` branch.

## Start a new project

```bash
git clone -b typescript https://github.com/<your-github-username>/setups.git my-project
cd my-project
direnv allow   # once per clone
nvim
```

## Combine setup blocks

Add Docker to any project:

```bash
# TypeScript / JavaScript + Docker
git clone -b typescript https://github.com/<username>/setups.git my-web-app
cd my-web-app
git clone -b docker https://github.com/<username>/setups.git .setups/docker

# Python + Docker
git clone -b python https://github.com/<username>/setups.git my-py-app
cd my-py-app
git clone -b docker https://github.com/<username>/setups.git .setups/docker

# Rust + Docker
git clone -b rust https://github.com/<username>/setups.git my-rust-app
cd my-rust-app
git clone -b docker https://github.com/<username>/setups.git .setups/docker
```

You can also combine language blocks with each other:

```bash
git clone -b python https://github.com/<username>/setups.git .setups/python
```

After adding or removing a block:

```bash
direnv reload
```

The flake loads `./block.nix` plus every `./.setups/*/block.nix`. `.setups/`
is git-ignored, and `.envrc` uses `use flake "path:."` so untracked blocks are
still visible to Nix.

## Latest Node / updating tools

The TypeScript and Angular blocks use `nodejs_latest`, not a pinned major
version like `nodejs_22`. It resolves to the newest Node in the nixpkgs
revision that `flake.lock` points to.

Each branch commits a `flake.lock`. After cloning a new project, refresh to the
latest nixpkgs/tool versions (including Node) with:

```bash
nix flake update
direnv allow   # or: direnv reload
```

## Python with uv

The `python` block includes `uv`, `pyright`, and `ruff`, and keeps a dev-shell
`python3` with `requests` from `python3.withPackages`.

### Single-file scripts without a `.venv`

Use PEP 723 inline metadata in the script:

```python
# /// script
# requires-python = ">=3.12"
# dependencies = ["requests"]
# ///

import requests
```

Then run it:

```bash
uv run script.py
```

`uv` uses a cached ephemeral environment, so no `.venv` is created. Neovim's
Pyright falls back to the dev-shell `python3`; add extra single-file libraries
to `python3.withPackages` in the `python` block's `block.nix` if you want
Pyright to resolve them in the editor.

### Project with `.venv`

```bash
uv init my-project
cd my-project
uv add requests
uv sync
uv run main.py
```

This creates `.venv/` and `uv.lock`. Pyright automatically chooses:

1. `$VIRTUAL_ENV/bin/python` if you activated a venv
2. `<project>/.venv/bin/python` if it exists
3. the dev-shell `python3` from `PATH`

So `.venv` projects work in Neovim without `source .venv/bin/activate`.
`.venv/` is git-ignored. To add libraries to the dev-shell Python instead:

```nix
(pkgs.python3.withPackages (ps: with ps; [
  requests
  # add other libraries here
]))
```

## Docker daemon on NixOS

The `docker` block provides Docker CLI, LSP, and lint/format tooling. To
actually run containers, enable Docker on NixOS:

```nix
virtualisation.docker.enable = true;
users.users.b14nk.extraGroups = [ "docker" ];
```

Rebuild and log out/in for the group change.

## Push this repository to GitHub

Create an empty repository named `setups` on GitHub, then run:

```bash
cd ~/setups
git remote add origin git@github.com:<your-github-username>/setups.git
git push -u origin main
git push origin --all
```

## Notes

- Actual project dependencies can still use the language's package manager.
  Language servers, linters, and formatters come from the Nix dev shell, not
  `node_modules/.bin` or `.venv/bin`.
- Run `direnv allow` once after each clone or after editing `.envrc`.
- When a project is finished, delete its directory and run
  `nix-collect-garbage -d` to reclaim unreferenced store paths.
