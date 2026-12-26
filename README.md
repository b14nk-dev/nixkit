# Nixkit

Nixkit builds project-specific development shells from small Nix blocks. Each
block lives on a `setup/<name>` branch in this repository. Projects keep their
manifest and locked flake inputs under one hidden `.nixkit/` directory.

```text
.nixkit/
├── manifest
├── flake.nix
└── flake.lock
.envrc
```

The root `.envrc` is required for direnv to load the project shell.

## Add tools to a project

From the project directory:

```bash
~/nixkit/nixkit add rust
~/nixkit/nixkit add python
```

`nixkit add <block>` records the block in `.nixkit/manifest`, generates
`.nixkit/flake.nix` and `.nixkit/flake.lock`, and builds the shell. It also
updates `.envrc`. Bare `nixkit add` rebuilds from the existing manifest and
lockfile, like installing dependencies from a project manifest.

Each block name maps to a branch named `setup/<name>`. For example, Rust uses
the `setup/rust` branch. Push new block branches to GitHub before projects
reference them.

## Share a project

Commit these project files:

- `.nixkit/manifest`
- `.nixkit/flake.nix`
- `.nixkit/flake.lock`
- `.envrc`

Another developer clones the project, runs `direnv allow`, and gets the same
block revisions and nixpkgs input from the lockfile. They can also enter the
shell directly with `nix develop path:./.nixkit`. They do not need the Nixkit
checkout to use the committed project environment.

To publish the block branches:

```bash
git push origin 'refs/heads/setup/*:refs/heads/setup/*'
```

The manager defaults to `github:b14nk-dev/nixkit`. Set
`SETUPS_REPO_URL=github:owner/repo` when adding blocks from a fork.

## Manage the project environment

```bash
~/nixkit/nixkit add rust python
~/nixkit/nixkit remove python
~/nixkit/nixkit add
~/nixkit/nixkit remove
~/nixkit/nixkit list
```

`nixkit remove <block>` removes a block from the project manifest and rebuilds
the shell. Bare `nixkit remove` removes this project's default nix-direnv shell
profile roots and runs `nix store gc`. Garbage collection is store-wide and
deletes only paths no active profile or GC root references. It leaves the
manifest and lockfile intact; entering the project again recreates its shell
root.

Project libraries can still use their normal package managers, such as
`npm install`, `uv add`, or `cargo add`. Nix dev tools remain in the shared
Nix store and can be reused by other projects.

## Create a block branch

Create a branch named `setup/<name>` containing a `block.nix` file:

```nix
{ pkgs }:
[
  pkgs.some-tool
]
```

Push that branch, then use `nixkit add <name>`. New block names use lowercase
letters and digits; no Nixkit script changes are needed.

Existing projects using `dev-setup`, `.devshell/`, or `.dev-setup/` migrate to
`.nixkit/` the next time a named `nixkit add` or `nixkit remove` command runs.
