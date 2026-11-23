# File types

This file is the file-type branch of [`writing-for-agents`](SKILL.md). Each
section covers one file type: what loads it and when. All but Memory files add
what that means for the writing. The loading facts are Claude Code facts. Each
section names the Claude Code docs page that holds them, so check that page
when a fact matters. Another harness loads files in its own way.

- [CLAUDE.md and CLAUDE.local.md](#claudemd-and-claudelocalmd)
- [AGENTS.md](#agentsmd)
- [Agent definitions](#agent-definitions)
- [Memory files](#memory-files): loading facts only
- [Output styles](#output-styles)
- [Project skills](#project-skills)

## CLAUDE.md and CLAUDE.local.md

Claude Code facts, from the docs page "How Claude remembers your project":

- Claude Code loads each `CLAUDE.md` and `CLAUDE.local.md` in the working
  directory and in every directory above it, in full, at session start.
- A file in a subdirectory loads when Claude reads, writes, or edits a file in
  that subdirectory.
- An `@path` import loads together with the file that imports it, so an import
  organizes a file and saves no context.
- A rule file in `.claude/rules/` with a `paths:` field loads only when Claude
  works on a matching file.
- `CLAUDE.local.md` is personal and stays out of version control. It exists
  only in the worktree where you created it.
- A non-fork subagent loads the same files, except the built-in Explore and
  Plan agents and a definition that sets `omitClaudeMd: true`.

For the writing: these files load on every session, so they hold the facts
that every session needs. A multi-step procedure goes to a skill. A rule for
one part of a codebase goes to a path-scoped rule. A rule that a session in
another worktree needs stays out of `CLAUDE.local.md`.

## AGENTS.md

Claude Code facts, from the same docs page, section "AGENTS.md":

- Claude Code reads `AGENTS.md` only when no `CLAUDE.md`, `.claude/CLAUDE.md`,
  or `CLAUDE.local.md` exists in the working directory or above it. The user's
  `~/.claude/CLAUDE.md` and the `.claude/rules/` files do not count for that
  check.
- A new `CLAUDE.local.md` in a repository that relies on `AGENTS.md` therefore
  stops Claude Code from reading the `AGENTS.md`.
- Two remedies keep both files. Put `@AGENTS.md` in a `CLAUDE.md`, or set the
  **Project instructions** setting to `claude-md-and-agents-md`.

For the writing: `AGENTS.md` is the file that other coding tools share. Claude
Code content goes in a `CLAUDE.md` below the `@AGENTS.md` import.

## Agent definitions

Claude Code facts, from the docs page "Create custom subagents":

- The body becomes the subagent's system prompt. The subagent does not get the
  Claude Code system prompt.
- The `description` is the pointer that the delegating agent reads, so the
  pointer rules in `SKILL.md` apply to it.
- A non-fork subagent starts fresh. It gets its system prompt, the task
  message, the `CLAUDE.md` files, a git status snapshot, and its `skills:`
  preloads. The main conversation's history, auto memory, and output style do
  not reach it. A fork inherits the whole conversation instead.
- A `skills:` entry injects the full skill at startup. A subagent cannot
  preload a skill that sets `disable-model-invocation: true`. Claude Code skips
  a missing preload and logs a warning to the debug log.
- `tools:` is an allowlist: the subagent loses every tool that the list leaves
  out, MCP tools included. `disallowedTools:` removes only the tools that it
  names.
- On macOS, Linux, and WSL, `Glob` and `Grep` are absent by default. A
  subagent gets them back when its `tools:` list names them and leaves out
  `Bash`. On Windows, both are in the default tool set.
- Claude Code ignores an unknown frontmatter field without an error.
- A user or project definition named `Explore` overrides the built-in Explore
  agent.
- A `memory:` field gives the subagent its own memory directory, and the first
  200 lines or 25 KB of its `MEMORY.md` load into its system prompt.

For the writing: a preloaded skill gets no progressive disclosure, so every
line of it is start load for that agent. An override of a built-in agent
states each built-in behaviour that it must keep.

## Memory files

Claude Code facts, from the docs page "How Claude remembers your project",
section "Auto memory":

- `MEMORY.md` loads its first 200 lines or its first 25 KB, whichever comes
  first, at the start of every session. Topic files load on demand.
- The memory directory belongs to a git repository. A main-thread session
  that starts anywhere in that repository, its worktrees and subdirectories
  included, loads the same memory. Outside a repository, the project root
  sets the directory.
- A non-fork subagent does not load the main conversation's memory.
- Auto memory stays on the machine where Claude Code wrote it.

An agent writes a memory by its own memory instructions, and this skill does
not govern its style.

## Output styles

Claude Code facts, from the docs page "Output styles":

- A style shapes the main conversation and a fork only. Every other subagent
  runs its own system prompt.
- On the full system prompt, a custom style drops Claude Code's software
  engineering instructions unless the style sets
  `keep-coding-instructions: true`. The shorter system prompt does not hold
  those instructions, so the field has no effect there.

For the writing: a rule that a subagent needs goes in its definition or in a
preloaded skill, because the style never reaches that subagent.

## Project skills

Here, a **project skill** is a skill about one project or one group of
repositories. The Claude Code docs use "project skill" for any skill in a
repository's `.claude/skills/` directory, whatever its topic. This section
covers both locations.

A project skill holds the agent-only working rules of the project: the layout
of the checkouts, who pushes where, the path from a branch to a merged change,
the conduct on issues and review threads, the tooling that the repositories
share, and the sections that a work order for the project quotes. It opens
with the fact that the rules follow from, such as who may post on the
project's repositories, so that the agent can apply the rules to a new case.

Each home for project knowledge has a different reach. Ask these questions in
order, and stop at the first yes:

1. Does the repository, its config, or its code state the fact? Then no
   document repeats it.
2. Does the rule hold in every project? Then it goes to the general skill that
   owns the topic.
3. Does every contributor need it, and do the repository's rules allow it in
   tracked text? Then it goes to the tracked `CLAUDE.md` or `AGENTS.md`, which
   reaches every contributor and every agent that reads the repository.
4. Does it hold for one checkout or one account only, such as a local tool
   path or a personal style choice? Then it goes to `CLAUDE.local.md`, which
   reaches one person in one checkout.
5. Must it reach a subagent, another worktree, or a session that starts
   outside the repository, or do the repository's rules keep it out of
   tracked text? Then it goes to a project skill, which a work order can name.
6. Otherwise, it goes to memory, which reaches a main-thread session in that
   repository. Memory holds in-flight state with a resume point and a delete
   condition, and a user fact that no file owns.

A project skill earns its always-loaded description only when steps 1 to 4
leave enough agent-only rules. A skill for a group of repositories holds the
rules that they share, and each repository's `CLAUDE.local.md` keeps its own
facts. Its description names the repositories and the topics. Its usual
trigger branches are work under the group directory and work on an issue, PR,
or thread of the organization. The description has this shape:

```text
Holds the working rules for <project> (<each repository>): <each topic>. Use
when <one trigger per distinct branch>.
```

Claude Code facts, from the docs page "Extend Claude with skills": a skill in
`~/.claude/skills/` loads in every project on the machine, and a skill in a
repository's `.claude/skills/` loads only in sessions in that repository. A
skill that the repository's rules keep out of tracked text, or that a session
outside the repository needs, therefore lives in `~/.claude/skills/`.
`paths:` patterns match only files under the current working directory, so a
session that starts elsewhere activates the skill through its description, not
through `paths:`. A subagent with the Skill tool can invoke the skill, and a
definition can preload it through `skills:`.

A project skill often holds account names and machine paths, so it stays out
of a set of files meant for sharing. A project skill in `~/.claude/skills/`
takes the name `project-<name>`, so that these skills sort together and a
shared set leaves them out by the pattern `project-*`.
