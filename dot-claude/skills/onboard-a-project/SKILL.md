---
name: onboard-a-project
description: >-
  First-session interview for a repo — inspect its existing conventions, ask
  the user which of their personal styles apply vs defer to project style,
  record the decisions in CLAUDE.local.md. Use when the first substantive
  work starts in a repo with no CLAUDE.local.md, or when the user asks to
  "onboard this project" / renegotiate style decisions.
---

# /onboard-a-project

Negotiate the user's style against the project's style once per repo, and
persist the contract.
The output is `CLAUDE.local.md` at the repo root. It loads automatically in
every future session, and it overrides the defaults of
`/software-engineering` and of the language skill.

## Process

1. **Inspect project conventions.** Read each one in the repo, and assume
   none:
   - Test framework and style: the framework, the test idioms, sub-case
     usage, and the test dir layout.
   - Formatter/linter config: the formatter and linter settings (quote
     style, line length) and the hook config.
   - Commit style: run `git log --oneline -20`, and check for Conventional
     Commits or a freeform log.
   - Ownership: the user's own repo, or a shared or upstream one. Check the
     remote and the contributors.

2. **Ask the user.** Use AskUserQuestion, with one dimension per question:
   - **Workflow**: the user's TDD workflow (red→green→refactor,
     diagnose-before-fix). The answer is almost always "the user's". Confirm
     it.
   - **Test format**: the user's (the idioms of the language skill), theirs,
     or hybrid (new files use the user's, edits match theirs).
   - **New test layers**: is it OK to add a new unit-test layer in the user's
     style alongside the existing tests? y/n.
   - **Commit format**: Conventional Commits (`/commit-message`), or match the
     project log.
   - Skip any dimension that the inspection made unambiguous, and state the
     assumption in place of the question. For example, the user's own repo
     means all the user's.
   - A dimension that the project leaves undefined takes the user's style
     until a maintainer corrects it. Record it with the words "until a
     maintainer corrects it", and record the correction in the same file
     when it comes.

3. **Write `CLAUDE.local.md`** at the repo root. Keep it terse, with one
   decision per line:

   ```markdown
   # Style contract (personal, not committed)
   - Workflow: the user's TDD (red→green→refactor, diagnose-before-fix)
   - Tests: their <framework> format for edits; new test files may use
     the user's idioms
   - New test layers: approved for <unit-test-dir>
   - Commits: Conventional Commits via /commit-message
   - <dimension>: the user's style, until a maintainer corrects it
   - Remotes: upstream = <project>, <owner> = <fork>
   ```

   Name the remotes by owner. `upstream` is the project, and each fork remote
   takes its owner's short name. Where the repo has forks, push to the
   agent's fork only. Write the names into `CLAUDE.local.md`.

4. **Keep it untracked**: if the repo does not ignore it, add
   `CLAUDE.local.md` to `.git/info/exclude`. That file is local-only, so the
   shared `.gitignore` stays untouched.

## Renegotiation

The user can rerun the interview at any time ("re-onboard", "change the style
contract"). Edit the existing `CLAUDE.local.md` in place, and keep every
decision that the user does not change. Do not recreate the file from scratch.

## Project skill

The `CLAUDE.local.md` of a repo is enough when every rule of the project
applies in that repo alone. A project gets a global skill, in
`~/.claude/skills/project-<name>/`, when its rules span several repos, or
when work that cuts across projects needs them. The `project-` prefix sorts
these skills together, and a shared set of skills leaves them out by the
pattern `project-*`.

- The skill holds the rules that the repos share. Per-repo tooling stays in
  the `CLAUDE.local.md` of that repo.
- The description names each repo and each path that triggers the skill.
  The `/writing-for-agents` file `writing-for-agents/FILE-TYPES.md`
  ("Project skills") holds the shape of the description and the test for
  each home of a project rule.
- The `CLAUDE.local.md` of each repo keeps one pointer line to the skill,
  above its own decisions:

  ```markdown
  Load /project-<name> first. It holds <shared topics> for every
  <project> repo.
  ```
