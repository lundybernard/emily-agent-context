---
name: pr-crafting
description: >-
  PR branch discipline from baseline to merge: one scope, mechanical
  first, no churn, bisectability, review fixes, and autosquash.
  Use when you create a branch, reorder or rewrite its commits, open a
  PR, answer a review, or merge the PR.
---

# /pr-crafting

This skill pairs with `/commit-message` (message format), `/git-workflow`
(general git rules), and `/github` (who may write what, where).

---

## Kind of PR

Name the kind before the branch starts. A PR is one kind, always: a feature
that needs a sweeping refactor or extensive ground-work, such as a
foundation for the feature, is two PRs, the refactor first.

- **Feature or bugfix**: work under `/tdd`. Cleanup (stage 1) and
  ground-work ("Ordering", Refactor first) may lead the branch.
- **Refactor**: a sweeping change to the structure of existing code, with
  no new feature and no major behavior change. Work under
  `/test-driven-refactor`, which replaces and extends the `/tdd` cycle. A
  small refactor is one no-behavior-change commit that the existing tests
  prove, and `/test-driven-refactor` starts where the change needs an
  oracle suite.
- **Base fix**: a red gate on the base branch that stage 1 stops on.

Where the project squash-merges every PR, cleanup and ground-work go into a
PR of their own before the behavior change, so that the change stays clear.
Where it merges all commits, they may lead the branch.

## PR lifecycle

Five stages, in order. Each ends on its completion criterion and names the
section or skill that owns its detail.

1. **Baseline.** Run the project's strict gate (lint, typecheck, tests,
   `sphinx -W`) on the base commit, and our lint (`/markdown-style`, the
   language skill) on each file that the branch edits. A branch built on a
   red baseline hides which commit owns a failure. Each file that the branch
   edits and that fails our lint on the base gets its lint pass ahead of
   the change, in a `lint:` commit that holds no other change, also where
   the project's CI does not run that lint, so that each later commit
   meets a clean lint result. Every other red result on the base, such as
   a failing test or a lint finding in a file that the branch does not
   edit, is not a cleanup that leads this branch: stop and report it. The
   fix of the base is a PR of its own, on the user's word only. The scope
   of the change can also include small cleanup of the files under change
   (a dead path, a comment that lies, a missing annotation), one concern
   per leading commit, so that they do not muddy the diff of the change.
   Done when the base gate has run, and our lint has run on each file that
   the branch edits.
2. **Build.** Compose the sequence under the sections below: one scope,
   mechanical first, no churn, bisectability. Issue-driven work
   carries `Resolves: #<issue>` on the commit that completes it.
   `/commit-message` owns the trailer block. Commit in small steps while you
   work. Before the first push for review, combine the commits into one commit
   per change that a developer cares about, and fold each fix into the commit
   that needs it. A red/green pair stays where `/tdd` calls for one.
   A commit that "Ordering: mechanical first" or `/git-workflow`
   ("One logical change per commit") sets apart, such as a reformat, a
   refactor, or a CI change, also stays its own commit.
   Done when the full gate passes at the tip, each commit meets
   "Bisectability", and each commit holds one whole change.
3. **Ready for review.** Run the repo's own pre-review tasks. Its
   `AGENTS.md` or contributor guide names them and the counts to report.
   The PR body is a table of contents: a bullet per logical change, one
   verification line, reviewer notes. The commits and the diff carry the
   evidence, so a reader finishes the body in a minute. A proof claim says
   exactly what its proof script tests, such as a match at the tip and not
   at each commit, because the reviewer reads the claim as the scope of
   the check. A body that an agent writes ends with the `Assisted-by`
   trailer lines that
   `/commit-message` (Trailers) defines: the line of the agent that writes
   the body, and one line per agent that wrote the branch, with no
   duplicate line. The PR then names its agents in the same form as its
   commits. Opening the PR is a GitHub write, and `/github` decides who
   says go. Done when the PR is open and its body fits that shape.
4. **Answer the review.** Each accepted change lands at the tip as
   `[REVIEW FIX] <type>: <summary>`, one commit per category of change
   (one style lens, one fact correction). The marker tells a reader at a
   glance that the commit answers the review and squashes away before
   merge. Per-target `fixup!` commits scatter one category across several
   commits and read worse. Reviewed commits stay as reviewed, so push
   fast-forward. The submitted review decides this shape, and an order
   that says "fold" on a reviewed PR is a conflict: deliver the
   `[REVIEW FIX]` shape and report the conflict. A branch that falls
   behind its base catches up with a local `git rebase -S` and a lease
   push, because GitHub's update-branch and sync-fork add merge commits
   and unsigned rebases. Every reply on a thread opens with the robot
   prefix and closes with the `Assisted-by` line (`universal`, Standing
   rules). Done when every thread has an answer and every accepted change
   has its `[REVIEW FIX]` commit.
5. **Merge.** On approval, split each `[REVIEW FIX]` commit by target,
   retitle each part `fixup! <target subject>`, and autosquash under the
   rewrite rules below. Push with `--force-with-lease=<branch>:<hash>`,
   and take the hash from a `git ls-remote` run just before. Force-push
   only a branch you own behind a PR you opened. Any other branch waits
   for its owner's word. The operator approves and merges.
   Done when the merged history carries no `[REVIEW FIX]` or `fixup!`
   subject, the backup refs are deleted, and dependent branches are
   rebased onto the result.

## Branch name

A branch is named after its change: `linkcheck-links`,
`docs-deployment-prose`. It carries no owner or author prefix such as
`<initials>/`. GitHub shows the fork owner beside every branch, so a prefix
repeats the UI and lengthens every refspec. The rule holds in every repo, and
for a branch that an agent creates on its own fork. A prefixed branch with an
open PR keeps its name. Rename only before the PR exists.

## One scope per PR

A branch carries one change scope. Every commit on it inherits that
scope, which is why the commit header leaves the scope slot empty
(`/commit-message`). A branch that needs several scopes is a smell:
split it into one PR per scope.

## Stacked PRs

Stack a PR only when the new work needs code that is not merged yet. A
stacked PR takes the unmerged branch as its base, and the first bullet of
its body says `Stacked on #<n>. Merge it first.` After the base merges,
rebase the stacked branch onto the default branch as a dependent
(`git rebase -S --onto`, "Fixups and history rewrites"). Then move the PR
to the default branch, and push the rebase after the move.

## Ordering: mechanical first

Mechanical and structural commits precede the behavior changes that depend on
them:

- **Reformat and lint pass first.** Apply the formatter, and the lint pass
  of stage 1, each in its own commit before any commit that edits the same
  files, also for a file that the branch first edits during the build.
  When the formatter clears findings of a rule that has its own fix commit,
  the reviewer notes name those sites, so that the reviewer can account for
  each finding that the fix commit does not touch.
- **Refactor first.** Ground-work, a small structural move that the change
  needs and the existing tests cover, lands as its own no-behavior-change
  commit before the code inside it changes. For example, split a large
  function into pieces in one commit, then change the pieces in the next. The
  reviewer sees "moved, unchanged", then "changed", and never both at once.
  Prove a "moved, unchanged" commit by comparing each moved block with its
  text at the base ref.
- **Apply vs enforce split.** The mechanical application (e.g.
  `lint: apply <formatter>`) and the policy that enforces it (the check added
  to the gate) are separate commits, and the application comes first. If a
  bigger commit introduces the gate command anyway, write its final form there
  instead of editing it later (no churn).
- Linter-driven commits use type `lint:`, not `style:`.

## No churn

Never introduce a hunk and then revert, rewrite, or move it in a later
commit of the same PR. Squash the change into the introducing commit instead.
A later commit that rewrites an earlier commit's lines is churn, even when
every commit is green.

- Attribute fixes with `git blame`: a comment or config edit belongs to the
  commit that introduced or last reworded that text.
- Prove a no-churn claim by script: blame each line that a commit removes
  at the commit's parent, and treat a blame inside the PR range as churn.
- Design the introducing commit in its final shape when a later PR commit
  would otherwise restructure it. For example, write the final task-graph
  layout up front, so that the later commit only adds entries.
- The only acceptable exceptions are forced sequences: a reformat that must
  precede edits, a generated lockfile that re-solves whenever the manifest
  changes, or the stub of a declared red commit (`/tdd`, Red commits).
- Edits to content that predates the PR are ordinary commits, not fixups.
- Curate the branch whatever the upstream merge method. Fold each bot
  autofix commit into the commit that it corrects. An upstream squash-merge
  policy is no reason to keep noise commits.

## Bisectability

Every commit passes the gates (lint, typecheck, tests), not only the tip,
except a declared `test(RED)` commit (`/tdd`, Red commits).
A commit that strengthens a gate (enables strict mode, adds a check,
unmasks a rule) carries its fallout fixes in the same commit or inherits a
tree where they already landed. During a rebuild, verify by running at least
the cheap gate at each commit and the full gate at the tip.

## Fixups and history rewrites

- Fixup commits use the git-native form: `git commit --fixup=<sha>`
  writes the `fixup! <target subject>` title that `--autosquash` places
  deterministically. A fixup for a commit that does not exist yet is a
  plain commit with its final title.
- The reviewer reads a small delta, never a rewritten branch:
  `[REVIEW FIX]` commits during review (lifecycle stage 4), the `fixup!`
  split and autosquash after approval (stage 5), proved by an empty
  `git diff <review-tip> HEAD`.
- Record the fork-point SHA when you create the branch, and fold onto
  that SHA. Another session's fetch or merge moves a branch name during
  the task. A move to a new base is its own step, with the base delta
  read first.
- Run `git -c sequence.editor=true rebase -i --autosquash -S <fork-point>`.
  The interactive form folds the fixups on every git version. Check that
  they folded before you push.
- A rename or move commit that sits above a target makes the fixups
  conflict. Fold the rename into the commits that added the files when it
  touches only those files, or rewrite each fixup into the pre-rename
  names and replay the rename last.
- Before any rewrite, create a backup branch of the current tip.
- After the rewrite, the final tree must diff empty against the pre-rewrite
  tip, except for deliberately introduced changes. Check with
  `git diff <old-tip> HEAD`, and account for every hunk. Every commit shows
  `G` under `git log --format='%cn %G?'` with the intended committer. A rebase
  rewrites the committer from the effective config, and a key is checked
  against the committer's account.
- A dependent rebases from its fork point,
  `git rebase -S --onto <new base> <old fork point>`, so that it carries
  only its own commits. A rebase from the base tip replays the merged
  commits as conflicts. A PR whose base changed gets no CI run from the
  retarget, so a dependent whose base changed the workflow pushes the
  rebase to get one.
- Preserve original commit messages and `Assisted-by` trailers through
  rewrites. Amend bodies only where the content moved.

## Disclosure

- The `/commit-message` skill owns the `Assisted-by` trailer format and rules.
- PR descriptions and PR comments open with the robot prefix and close with
  the `Assisted-by` line, as the `universal` skill states (Standing rules).
