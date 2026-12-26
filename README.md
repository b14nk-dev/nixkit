# Setups

Per-project Nix dev shells + [direnv](https://direnv.net/) for Neovim language
tooling. Neovim keeps only editor/config tools globally; each branch in this
repository holds a dev shell for one project type.

## Branches

| Branch | Project type | Tools provided by the dev shell |
| --- | --- | --- |
| `typescript` | TypeScript / JavaScript | `nodejs_22`, `typescript`, `typescript-language-server`, `vscode-langservers-extracted`, `tailwindcss-language-server`, `prettier`, `eslint` |
| `angular` | Angular | `nodejs_22`, `typescript`, `angular-language-server`, `vscode-langservers-extracted`, `tailwindcss-language-server`, `prettier`, `eslint` |
| `python` | Python | `python3`, `pyright`, `ruff` |
| `rust` | Rust | `rustc`, `cargo`, `clippy`, `rustfmt`, `rust-analyzer` |
| `devops` | Shell / Docker / YAML / Markdown / TOML | `bash-language-server`, `shellcheck`, `shfmt`, `hadolint`, `dockerfile-language-server`, `yamllint`, `yaml-language-server`, `marksman`, `taplo` |

## Start a new project

Clone the branch for the project type into a new directory:

```bash
git clone -b python git@github.com:<your-github-username>/setups.git my-project
cd my-project
direnv allow   # once per clone
nvim
```

After `direnv allow`, direnv activates the dev shell automatically whenever you
enter the directory. Tools are then on `PATH` only for that directory.
Launch Neovim from a terminal inside the project (or use `direnv exec . nvim`)
so it inherits the dev shell environment.

## Push this repository to GitHub

Create an empty repository named `setups` on GitHub, then run:

```bash
cd ~/setups
git remote add origin git@github.com:<your-github-username>/setups.git
git push -u origin main
git push origin --all
```

## Notes

- Actual project dependencies can still use the language's package manager
  (`package.json`, `pyproject.toml`, `Cargo.toml`, etc.). Language servers,
  linters, and formatters come from the Nix dev shell, not `node_modules/.bin`
  or `.venv/bin`.
- Run `direnv allow` once after each clone or after editing `.envrc`.
- When a project is finished, delete its directory (or remove the dev-shell
  reference) and run `nix-collect-garbage -d` to reclaim the store paths that
  are no longer referenced.
