---
name: git-workflow
description: >-
  Repo-agnostic git process: signing, where git runs, shared-repository
  hazards, one logical change per commit. Use when you author, amend, or
  rebase a commit, or push or fetch in a repository that sessions share.
---

# /git-workflow

This skill covers the git process itself, whatever the repository holds: notes,
config, docs, or code. It pairs with `/commit-message`, which owns the message
text. "Branch history" below says when `/pr-crafting` loads.

## Signing

Sign every commit with your own key. Pass `-S` to `git commit`, `rebase`, and
`--amend`, because the harness disables `commit.gpgsign` at command scope.

## Where git runs

Run git from the working directory, never `git -C <path>`. Reach a worktree or
another repository with `cd <path> && git <command>` inside one command.
Permission rules match on the command prefix, and a path flag ahead of the
subcommand defeats them. A work order for a nested agent carries that same
form, never a `git -C` example.

A repository whose git-dir sits outside its work tree is invisible from that
work tree. Every command carries `--git-dir=<git-dir> --work-tree=<work-tree>`,
or the alias that the project defines for that pair. The project's README names
both.

## Shared repositories

Worktrees of one repository share the stash stack, the local branches, and
the remote-tracking refs, so another session can change what you read. Read
another revision with `git show <ref>:<path>`, name a rebase base by its SHA,
fetch scratch refs to `refs/worktree/<name>`, and push with an explicit
refspec: `git push -u <remote> <branch>:<branch>`. A branch created from
`<remote>/<base>` tracks that base. Under `push.default=upstream`, a bare
`git push` then fast-forwards the base branch with your commits. Under the
default setting, git refuses the bare push. Read the fetched ref
(`<remote>/<base>`) or
`git ls-remote`, not `FETCH_HEAD`, because the next session's fetch rewrites
`FETCH_HEAD`.

A scratch clone of a shared repository uses `git clone --no-hardlinks` or a
`file://` URL, and nobody runs `chmod -R` on a scratch tree, because a
local-path clone shares object files with its source by hardlink.

## One logical change per commit

A commit holds one logical change: one fix, one feature step, one refactor,
one docs change. A subject that needs "and" describes two commits. A
mechanical change, such as a rename, a format, or a move, never rides with a
behavioural one. An unrelated fix that the order or the user asked for gets
its own commit. A snapshot repo follows the same rule per snapshot. Stage
each commit by explicit path, because `git add -A` sweeps untracked files and
unrelated edits into it.

Dependency and config changes (version constraints, lockfiles, CI, build
settings) get their own commits. Name them to the user in one sentence
before the commit, because the user may want them out of history.

## Message text

Load `/commit-message` before you write the message. It owns the header
format, subject and body mechanics, the no-body default, and the mandatory
`Assisted-by` trailer.

## Branch history

Load `/pr-crafting` before you create a branch (`git switch -c`,
`git worktree add -b`), before you change one's history (`git rebase`,
`git commit --amend`, `git commit --fixup`), and before you open a PR from it.
Without it, a branch needs a later rewrite to fix its commit order. A commit
on the current branch, with no branch creation, no history rewrite, and no
PR, does not need `/pr-crafting`. The exception is the first commit of a
task, which names the kind of PR (`/pr-crafting`, "Kind of PR").

`/pr-crafting` owns the branch: one scope per branch, mechanical-first
ordering, the no-churn rule, per-commit bisectability, `--fixup` and
autosquash, and history rewrites.
