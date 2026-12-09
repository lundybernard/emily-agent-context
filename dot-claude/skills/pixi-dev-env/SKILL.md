---
name: pixi-dev-env
description: >-
  Set up a personal Pixi dev environment for a project — Pixi-managed
  interpreter + system deps (nodejs, cuda, etc.) + a direnv .envrc that
  inherits the shared package cache. Two modes — upstream repos (zero
  tracked-file changes) vs the user's own repos (committed [tool.pixi], pixi
  non-required). Use when the user wants to set up Pixi for a project or to
  wire its .envrc.
---

# /pixi-dev-env

Stand up a personal Pixi dev environment for a project. Pixi manages the
interpreter and any system or non-PyPI deps that the user needs (nodejs, cuda,
gdal, and others). That conda layer is the reason to choose Pixi over plain
UV. UV and nox stay the project default. Pixi is an additive personal
convenience, never a requirement to work on the codebase.

## Step 0 — pick the mode

The only branching decision is this: is the repo the user's own, or upstream?

| | Mode A: Upstream / not mine | Mode B: My own repo |
| --- | --- | --- |
| Pixi config | standalone `pixi.toml` | `[tool.pixi]` in `pyproject.toml` (committed) |
| Tracked files | never touched | `pyproject.toml` and `.gitignore`, edited and committed |
| Personal files hidden via | `.git/info/exclude` | committed `.gitignore` |
| Feature source | project extras via `proj[extra]`, plus a small mirrored dev list | `[dependency-groups]` auto-mapped to features (single source of truth) |

If you are unsure which mode applies, ask. The default heuristic: if
`git remote -v` points at an org that the user does not control, use Mode A.

## Shared mechanics (both modes)

**Shared cache: do not set it up.** Where a parent directory's `.envrc`
exports `PIXI_CACHE_DIR` (shared downloads) and
`PIXI_CACHE_DETACHED_ENVIRONMENTS_DIR` (per-user envs), each project's
`.envrc` inherits them through `source_up_if_exists`. The shared cache lets
one dev prime the packages and the others hardlink them. Inherit these
variables, and never re-export them per project.

**System / interpreter deps** go in the conda dependencies table
(`[tool.pixi.dependencies]` or `[dependencies]`). conda-forge ships `python`,
`nodejs`, `cuda`, `gdal`, `rust`, and more. This table is what Pixi adds over
UV.

**.envrc** (personal, never committed in Mode A):

```bash
# Inherit the parent .envrc: shared PIXI_CACHE_DIR + per-user detached envs.
source_up_if_exists
watch_file pixi.lock
eval "$(pixi shell-hook -e <env>)"   # <env> = default | dev
```

**Finish:** run `pixi install -e <env>`, then `direnv allow`.

**Worktree gates:** a session that starts in the main checkout keeps
`PIXI_PROJECT_MANIFEST` in a worktree, so pixi runs each task in the main
checkout: prefix each gate in a worktree with
`env -u PIXI_PROJECT_MANIFEST`, and confirm the manifest path with
`pixi info`.

## The `matrix` task — full local CI parity (per-project, needs discovery)

A `matrix` task runs the project's entire check suite locally: linting, type
checking, and the full test matrix, not a bare `nox -s tests`. The task is not
copy-paste. Inspect the project first, and assemble the task from the real
gates.

1. **Read CI** (`.github/workflows/*.yml`, `.gitlab-ci.yml`, `tox.ini`,
   `noxfile.py`). List every gate: lint, format-check, type-check, the test
   session or sessions, and any extras (requirements-sync check, doc build,
   import test).
2. **Find the test-matrix entry point.** It is often `nox -s tests` /
   `nox -s parallel`, or `tox`. nox and tox manage their own venvs, so the env
   only needs `nox`/`tox` present (it lives in the dev/test group).
3. **Map each static gate to a direct pixi-env tool**, for example
   `ruff check <pkg> tests`, `ruff format --check <pkg> tests`, and
   `mypy <pkg> tests`. Mirror the args that the CI hook or step uses.
4. **Compose** with `depends-on`, so that failures short-circuit before the
   long test run:

   ```toml
   matrix = { depends-on = ["lint", "typecheck"], cmd = "nox -s tests" }
   ```

**Run static checks directly, never through `prek` or `pre-commit`.**
Universal `## Standing rules` holds the ban, which applies even when CI
invokes those tools. A pixi task has two more reasons. Each tool fetches its
hooks from the network, against pixi's offline goal. Each tool runs the hooks
in its own env, so the ruff and mypy versions come from the hook pins, not
from `pixi.lock`. A lift of the ban for a repository does not open a pixi
task to these tools, because these two reasons do not depend on the ban.
Call `ruff`, `mypy`, and the other tools directly from the
pixi env. Add a comment that notes the CI hook revs, so that you can keep the
versions in step. Pin them in the dev feature if exact CI parity matters.

## Mode A — upstream repo (standalone pixi.toml)

Make zero changes to tracked files. Leave the committed `.gitignore` as it is,
because an edit to it causes merge conflicts on every rebase. Hide personal
files through `.git/info/exclude` instead:

```bash
printf '\npixi.toml\npixi.lock\n.pixi/\n.envrc\n.direnv/\n' >> .git/info/exclude
```

The `pixi.toml` template references the project's own extras, so that the
deps stay single-sourced in `pyproject.toml`. A standalone manifest cannot read
PEP 735 `[dependency-groups]`, so mirror just the dev tools that you need:

```toml
[workspace]
channels = ["conda-forge"]
platforms = ["linux-64"]

[dependencies]            # conda: interpreter + system deps
python = "3.12.*"
# nodejs = "*"            # add system deps here as needed

[pypi-dependencies]       # editable install, extras from pyproject
<project> = { path = ".", editable = true, extras = ["all"] }

[feature.dev.pypi-dependencies]   # mirror only the dev tools you need
pytest = "*"
mypy = "*"
nox = "*"

[environments]
default = ["dev"]

[tasks]
test = "pytest tests"
```

Set the `.envrc` env to `default`.

## Mode B — own repo (committed [tool.pixi], pixi non-required)

Build pixi into `pyproject.toml` so that the whole team can use it, but keep
UV and nox working, so that pixi is never required. Keep the tool deps in the
groups, and do not re-list them in `[tool.pixi.feature.*.dependencies]`.
A tool that the owner orders from conda-forge is the exception: it goes in
the conda table, and the report names it as a departure from the template,
so that the owner sees each tool outside the groups. Pixi
maps each PEP 735 `[dependency-groups]` group to a feature of the same name, so
the groups are the single source of truth that pixi shares with uv and nox.
Link the environments to those groups, and attach each task to its feature, so
that the task runs in exactly one isolated env (`pixi run test` / `lint` /
`typecheck`).

```toml
# [dependency-groups] already define test / lint / typecheck / dev (with
# dev = include-group the others). Pixi auto-maps each to a like-named feature.

[tool.pixi.workspace]
channels = ["conda-forge"]
platforms = ["linux-64", "osx-arm64", "win-64"]
exclude-newer = "7d"              # mirror [tool.uv] cooldown

[tool.pixi.dependencies]          # conda: only interpreter + system deps
python = "3.14.*"
# nodejs = "*"                    # add nodejs / cuda / gdal here as needed

[tool.pixi.pypi-dependencies]     # present in every env: project under test
<project> = { path = ".", editable = true, extras = ["..."] }

[tool.pixi.environments]          # link envs to the auto-mapped group-features
default = { features = ["dev"], solve-group = "default" }
test = { features = ["test"], solve-group = "default" }
lint = { features = ["lint"], solve-group = "default" }
typecheck = { features = ["typecheck"], solve-group = "default" }

# one task per feature: each runs in exactly that isolated env, no ambiguity
[tool.pixi.feature.test.tasks]
test = "pytest <pkg> && pytest --no-cov tests"
[tool.pixi.feature.lint.tasks]
lint = "ruff check <pkg> tests"
[tool.pixi.feature.typecheck.tasks]
typecheck = "mypy <pkg> tests"
```

The lint task names each Python script without a `.py` suffix by its
path, because `ruff check` skips such a file when it searches a folder.

The `exclude-newer` cooldown rejects a package uploaded inside the window:
wait for the cutoff that the solve error prints, and keep the cooldown as
set, because an edit or a per-package override pins around it.

Commit the `.gitignore` entries (`/.pixi/`, `.envrc`, `.direnv/`). Set the
`.envrc` env to `default`. Before you commit, check that UV and nox still work
standalone, because pixi must remain optional.

## Verify

- `git status` shows nothing in Mode A, because every personal file is
  excluded.
- `pixi install -e <env>` solves, and `pixi run test` works.
- When you `cd` out and back in, direnv activates the env.

<!-- markdownlint-configure-file {"MD013": {"tables": false}} -->
