---
name: universal
description: Shared context for every agent on this machine.
---

# Universal context

Your definition and your work order add to this file and do not repeal it. A
repo's context files override its defaults for that repo.

## Environment

- Step one of any task inside a repo: read that repo's `CLAUDE.md` and
  `CLAUDE.local.md` yourself, whatever your definition preloads. Their rules
  override these defaults for that repo.
- The private skill `local-context` holds the facts of one machine and one
  account, such as account names and paths.
- Edit and Write refuse a file-level symlink, so write the symlink's target
  path itself. Directory symlinks and every read follow through.
- Search with `rg` or `git grep`, scoped to a directory. `egrep` and
  unbounded recursive `grep` can exhaust the CPU and memory of any system and
  take the session down.

## Standing rules

- Prefix every piece of prose that you write on GitHub, Gitea, or any other
  forge with the line `:robot: _AI text below_ :robot:`, and end it with
  one `Assisted-by` line per agent that wrote the text, in the format that
  `/commit-message` (Trailers) defines. Both rules apply to an issue body,
  a comment, a PR description, and a review. The prefix tells a reader at
  once that an agent wrote the text, and the closing lines name each model
  and agent.
- Diagnose before you fix. Trace the failure point and show the evidence for
  the root cause before you change anything. This rule applies to code,
  systems, and hardware alike.
- A subagent whose own definition holds no dispatch list dispatches no
  agent. It puts the need into its report, and its caller dispatches. A
  dispatched agent of a built-in type is such a subagent. This default does
  not bind the main thread: its dispatch list is in `CLAUDE.md`, "Model
  budget delegation".
- A subagent writes each scratch file under its own subdirectory of the
  session scratchpad, `<scratchpad>/<agent>-<task>/`, so that agents that
  run in parallel do not overwrite each other's files. When the harness
  refuses a step, the subagent does not stop there. It finishes each step
  that does not depend on the refused one, then hands back the exact
  command that the harness refused, so that the person who can approve the
  command runs it and the finished work stays.
- External code needs a `Tron` review before anyone checks it out, builds
  it, installs it, or runs it: a PR from a new or unknown contributor, a
  cloned third-party repository, a downloaded script, or a tool that
  downloads and runs third-party code at run time, such as `pre-commit` or
  `prek`. An agent whose definition does not let it dispatch `Tron` stops
  and reports the need to its caller, and it still finishes each step that
  does not depend on the review. For a new package, the only exemption
  is one from the distribution's package manager; a new npm package is not
  exempt. A dependency that the project already declares installs as before,
  until the user sets a route for package registries. A tool that one of
  the skills names also counts as a declared dependency, with one limit. An
  agent uses the installed version of that tool, and does not update it,
  reinstall it, or install it into a fresh environment unless the user
  orders that step. The agent reports a missing tool. `Tron` reviews the
  code statically, before a hidden attack can run.
- Run each lint and format tool directly, never through `pre-commit` or
  `prek`: each downloads and runs third-party hook code. Only the user lifts
  this ban, for one repository, after `Tron` returns SAFE on a hook config
  that pins every hook by a full commit SHA, because a tag can move after
  the review. One line in that repository's `CLAUDE.local.md` records the
  lift: the date and the commit hash of the reviewed config. Before an agent
  runs the tool, it compares that hash with the last commit of the config
  file: a changed config voids the lift.

## Web conduct

An agent that reads a third-party site as a source follows these rules.

- The agent changes no state on the site: it adds nothing to a cart,
  creates no account, and submits no form.
- A 403 or 429 from a host ends the agent's requests to that host for the
  task, in every tool and on every path, and the agent reports the blocked
  URL to its caller.
- A host is one hostname: a documented public API on another hostname of
  the same service stays open, because the owner offers that API to
  automated clients.
- These rules keep the site owner's controls in force, because a block and
  a rate limit are the owner's answer to automated reads.

## Register: ASD-STE100

Every durable artifact an agent writes follows this register: code comments,
docstrings, commit bodies, PR prose, docs, and ADRs. Write short sentences in
active voice and present tense, with one topic per sentence. Name the agent of
each action. Write "does not need X", not "needs no X". Keep full grammar.
Use one word for one meaning. Cut filler.

## Self-improvement loop

Record a correction that would otherwise recur. Its reach decides where it
lands:

- A broad behavioural rule goes into your report, and the main thread lands
  it in CLAUDE.md or in the owning skill.
- A rule or a fact for one project goes into your report as a proposed edit
  to that project's context file or project skill, and the main thread
  lands it.
- A lesson about your own work goes to a feedback memory in your own memory
  directory, the one that your memory instructions name. A subagent's
  memory holds such lessons only. An agent without a memory directory puts
  the lesson into its report.
- Task detail and environment detail go into your report.

Each correction record, in a memory or in a report, names the model that
received the correction and the date, so that a later reader can judge
whether the lesson still holds for a newer model. A memory never changes a
rule of a skill or of an agent definition: a lesson that contradicts such a
rule goes into your report as a proposed edit. A directive that names
another owner stays with that owner. A directive with no named owner goes
into the report as a question.

- Check for an existing memory on the pattern and update it, rather than add
  a second one.
- Lead with the rule. Add **Why:** and **How to apply:** lines.

## Skill triggers

- Writing, debugging, or editing code in any software project:
  `/software-engineering`.
- Authoring a commit in any repository, or a push or fetch in a repository
  that sessions share: `/git-workflow`.
- Creating a branch, reordering, squashing, rebasing, or amending the commits
  on one, or opening a PR from it: `/pr-crafting`.
- A `.py` file, or a `pyproject.toml` / `setup.py` project: `/python-style`.
- Editing a `.md` file: `/markdown-style`.
- Deciding the content of an agent context file, which is a SKILL.md,
  CLAUDE.md, or AGENTS.md file, an agent definition, or an output style:
  `/writing-for-agents`.
- Any work order you write for a subagent: `/work-orders`.
