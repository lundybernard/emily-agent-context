---
name: commit-message
description: >-
  Commit-message text: the Conventional Commits header, Chris Beams subject
  and body mechanics, the ASD-STE100 register, and the mandatory Assisted-by
  trailer. Use when you write a commit message or stage changes to commit.
---

# /commit-message

Write the message terse and exact. Prefer the why to the what.

## Standards

The message follows two standards, which this skill does not restate:

1. **Conventional Commits 1.0.0** (conventionalcommits.org/en/v1.0.0): header
   `type(scope): description`, `!` and `BREAKING-CHANGE:` footers, trailers.
2. **Chris Beams, "How to Write a Git Commit Message"** (cbea.ms/git-commit).

## Register

The ASD-STE100 register in `universal` applies to all message prose. Leave
out design narration and dev-process commentary. Rewrite a message that fails
this register before output.

## House rules

- The body says only what the commit adds to the codebase. Never repeat what
  code comments or docstrings in the diff already say.
- Messages are environment-neutral. They carry no personal-system or dev-setup
  specifics and no unrelated project names.

## Subject

- Write `<type>: <summary>`, and leave the scope slot empty. A branch carries
  one change scope, so a scope repeats the same noun on every commit of it.
- `(RED)` is the one marker that the scope slot takes: a red commit reads
  `test(RED): <summary>`. Only red commits take it. Green is a commit's
  default state, and the refactor phase is already the `refactor` type.
- Types: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `build`,
  `ci`, `lint`, `style`, `revert`. A linter-driven commit uses `lint`.
- Lowercase the first word of the summary, unless it is a proper noun or an
  identifier such as `HEAD`. The Beams capital applies to a bare subject
  with no prefix.
- The summary names the concrete thing changed: the symbol, class, module,
  or file. Interpretive and rationale words go in the body, which says why.
- Keep the subject to 50 characters or fewer when possible, with a hard cap of
  72. End it without a trailing period.

## Body

- No body is the default. A body must earn its place. When in doubt, leave it
  out.
- A self-explanatory change takes a subject only: placeholder or dead-code
  removal, renames, mechanical or linter-driven edits.
- Add a body for a non-obvious *why*, migration notes, or linked issues.
- Always add a body for breaking changes, security fixes, data migrations, and
  reverts. Never compress these to a subject line.
- Wrap the body at 72. Write bullets with `-`, not `*`.
- A body that enumerates several changes or findings is a short lead-in line
  that ends in a colon, then one `-` bullet per item. It is never a prose
  paragraph that strings the items together.
- A `test(RED)` body is empty or a short bullet list of the behaviours the
  tests cover, with no lead-in line, because the subject is the lead-in. Test
  names, failure text, and gate results are verification evidence and belong
  in the hand-back report and the PR reviewer notes.

## Trailers

Every commit carries an `Assisted-by` trailer, without exception.

Issue references (`Resolves: #<issue>`, `Refs: #<issue>`) and `Assisted-by`
close the message in one contiguous block, with the references first and no
blank line between them. Write `Resolves`, not `Fixes` or `Closes`: the change
resolves the issue, and the ticket closes once a reviewer confirms it. The
kernel reserves `Fixes:` for a commit SHA. Keep the colon, so git reads the line
as a trailer and GitHub still links the issue. Write a breaking-change footer
in that block as `BREAKING-CHANGE:`, the form with a hyphen. Git does not read
`BREAKING CHANGE:` as a trailer, so that line can stop git from reading the
block, the `Assisted-by` line included.

Write one `Assisted-by: <harness>:<model>` line per distinct assistant that
materially contributed. Put the lines in chronological order, with no duplicate
lines. Each line names the actual harness and model of the contributing
session. A subject-only commit still carries the block. An amend that changes
the tree or the message adds the amending agent's line when the block lacks
it. A line that already names the same harness, model, and agent is that line.

Append the authoring agent's name in brackets:
`Assisted-by: claude-code:<model-id> [<agent name>]`. `<model-id>` is the bare
model ID: the one that the session's own system prompt states, minus any
bracketed suffix that marks a context window or variant. A prompt that states
`<model-id>[1m]` signs as `claude-code:<model-id> [<agent name>]`. Never copy
an ID from an older commit or from a skill, because it changes with each model
release. A subagent signs with its own agent name. The main-thread session
signs with the marker name of its account, which the private skill
`local-context` holds. The bracket is also an audit mark. A commit without
one signals work outside this skill. Drop the brackets on patches bound for
an external upstream that uses the plain kernel format.

Preserve existing trailers byte-exact through history rewrites. Every vendor
uses the same format (e.g. `Assisted-by: <harness>:<model>`). AI never appears
in `Signed-off-by:`.

## Never goes in

- "This commit does `<X>`", "I", "we", "now", "currently": the diff says what
- "As requested by `<person>`": use a `Co-authored-by:` trailer
- "Generated with Claude Code" or any other attribution blurb: the
  `Assisted-by` trailer is the whole disclosure
- Emoji, unless project convention requires it

## Examples

The examples show layout only. Derive every value from the diff and the
session at hand. Never carry an example's issue number, model ID, or wording
into a real message.

A self-explanatory subject, a blank line, then the trailer block:

```text
refactor: rename <old symbol> to <new symbol>

Assisted-by: <harness>:<model> [<agent name>]
```

The body carries the why. The references and `Assisted-by` form one contiguous
block, with no blank line between them:

```text
refactor: remove <function> from <Class>

Superseded by <replacement>.

Resolves: #<issue>
Assisted-by: <harness>:<model> [<agent name>]
```

## Boundaries

This skill owns the message text. `/git-workflow` owns the commit itself:
signing, staging by path, and where git runs. Load `/pr-crafting` for branch
work only: before you create a branch, change its history, or open a PR from
it. When a request asks for the message alone, output it in one code block.
