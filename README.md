# Project development setup manager

Each tool block lives on its own branch (`setup/rust`, `setup/python`, and so
on). This repository provides the `setup` command. A project gets its own
manifest and generated Nix flake, so its dev tools are selected and locked in
the project rather than installed in the NixOS system profile.

Project setup files are grouped under one hidden directory:

```text
.dev-setup/
├── manifest
├── flake.nix
└── flake.lock
.envrc
```

The root `.envrc` remains so direnv can discover and load the project shell.
Existing projects using `dev-setup` and `.devshell/` are moved to this layout
the next time you run `setup add <block>` or `setup remove <block>`.

## Add tools to a project

From the project directory, run:

```bash
~/setups/setup add rust
~/setups/setup add python
```

`setup add` records names in `.dev-setup/manifest`, generates
`.dev-setup/flake.nix` and `.dev-setup/flake.lock`, and builds the environment.
It also writes an `.envrc` that loads that project flake. Run `direnv allow` if
direnv is not installed or did not approve the file automatically.

The block name maps to a branch named `setup/<name>` in this repository. For
example, `setup add rust` adds the `setup/rust` branch as a non-flake input.
The project flake combines the selected block package lists into one dev shell.

## Share the project

Commit these project files:

- `.dev-setup/manifest` — selected block names and setup repository reference.
- `.dev-setup/flake.nix` — generated dev shell definition.
- `.dev-setup/flake.lock` — pinned nixpkgs and block branch revisions.
- `.envrc` — direnv entry for the project shell.

Push the setup block branches to GitHub. Another developer clones the project
and runs:

```bash
direnv allow
```

Nix uses the committed lock file to recreate the same block revisions and
nixpkgs inputs. `direnv` then activates the project shell when they enter the
directory. They can also run `nix develop path:./.dev-setup` directly. The other
developer does not need this setup manager checkout to use the committed
project environment; it is only needed to edit the project's block list.

To publish the local block branches, use:

```bash
git push origin 'refs/heads/setup/*:refs/heads/setup/*'
```

The manager defaults to `github:b14nk-dev/project-flakes`. For a fork or a
different block source, set `SETUPS_REPO_URL=github:owner/repo` when running
`setup add`.

## Manage the project environment

```bash
~/setups/setup add rust python
~/setups/setup remove python
~/setups/setup add
~/setups/setup remove
~/setups/setup list
```

With block names, `add` and `remove` update the project manifest and lock.
Bare `setup add` regenerates the flake from `.dev-setup/manifest` and rebuilds the
environment. Existing locked revisions stay pinned unless an input changes or
the lock is explicitly updated. Bare `setup remove` removes this project's
default nix-direnv shell profile roots and runs `nix store gc`.
Project libraries can still use their normal package managers, such as
`npm install`, `uv add`, or `cargo add`.

After bare `setup remove`, re-entering the project recreates the dev-shell
root. Cleaning does not remove the project's manifest or lockfile. Garbage
collection is store-wide and deletes only paths that no active Nix profile or
GC root references.

Nix stores downloaded tools in its shared store, so different projects can
reuse identical packages. Removing tools from a project makes their old store
paths eligible for garbage collection when no other profile or environment
references them; it does not delete shared packages that another project uses.

## Create a block branch

Create a branch named `setup/<name>` containing a `block.nix` file:

```nix
{ pkgs }:
[
  pkgs.some-tool
]
```

Push that branch. The project command accepts lowercase block names containing
letters and digits, so a new block can be used with `setup add <name>` without
editing the manager script.
