---
name: adr-write
description: >-
  Write a single Architecture Decision Record file with the canonical format
  (Context / Decision / Options as [pro]/[con] subsections / Rationale /
  Consequences). Use when adding one ADR to an existing decisions directory.
---

# Writing a single ADR

This skill holds the canonical format for one Architecture Decision Record
file. It is the shared primitive: `adr-directory` (grouped feature/migration
ADR directories) and `adr-retrospective` (foundational backfill) both produce
files in this format. They reference this skill instead of redefining it.

When the project already has a decisions directory, write only the new file.
Do not reconstruct the whole structure. Read one or two existing ADRs in the
project first to match its conventions.

## Scope

An ADR records a decision about the application's own architecture and
behaviour. A dev-tooling, CI, or documentation decision records its
rationale in the commit message, and in a comment beside the config
when a reader needs it at the point of use.

## Where ADRs live

The default directory is `docs/decisions/`. Some projects use `docs/adr/`.
Check the project's existing layout and its `CLAUDE.md` before you write. The
file format below is identical whatever the directory name.

## File naming

- **One global sequence, no number used twice.** Standalone ADRs, group
  directories, and group member ADRs all draw from the same
  `docs/decisions/` counter.
- **Standalone decision:** `docs/decisions/NNNN-title.md`.
- **Inside a grouped directory:** the group dir takes its own number, which
  names the umbrella decision. Each member ADR takes the next free global
  numbers: `docs/decisions/0008-topic/0009-title.md`.
- A file name is a four-digit prefix and a descriptive kebab-case name
  (`0002-bar.md`).

Numbers on an unmerged branch are work-in-progress placeholders. A number
is final only once the ADR merges to the main branch, because another
branch may claim it first. When you rebase, renumber to the next free
numbers on the base branch, and update every reference to them.

## File format

```markdown
# Title

Date: YYYY-MM-DD
Status: Proposed | Accepted | Deprecated | Superseded by NNNN
Supersedes: NNNN

## Context
<What problem required a decision. What constraints existed.>

## Decision
<What was decided. Be specific — name the class, method, or convention.
Present tense: describe what the change implements.>

## Options considered

### Option name (chosen)

- reason it helps [pro]
- reason it costs [con]

### Other option

- reason [pro]
- reason [con]

## Rationale
<Why the chosen option over the others. Include philosophy, not just
mechanics. If the decision was pragmatic or a workaround, say so explicitly.>

## Consequences
<What became easier or harder. What future decisions this constrains.
What callers or contributors must know.>
```

Each option is a `### <Option name>` subsection with `[pro]` and `[con]`
bullets, never a `| Option | Pros | Cons |` table. The chosen option carries
`(chosen)` in its heading.

## Length and altitude

Shorter is better, and 100–150 lines is a good target. A longer ADR is
acceptable when the decision needs the length. Past 200 lines, the ADR
almost certainly carries content that belongs in another file.

An ADR records what was decided and why, at the altitude that a future reader
needs to judge whether the decision still holds. It is not the specification
of the thing decided.

Push this content out of the ADR, to DESIGN.md, PLAN.md, or the code:

- field lists, envelopes, schemas, wire formats, grammars
- formulas with tuning tables, worked examples, unit conversions
- file paths, directory layouts, module and function names beyond the
  one needed to name the decision
- migration commands, backfill procedures, rollout sequencing
- CLI/API surface, sort orders, timezone handling
- test plans and acceptance criteria (REQUIREMENTS.md)

If you are writing "the envelope carries `<field>`, `<field>`, …", stop.
Name the choice, such as "adopt the `<name>` event envelope", and link the
spec.

## One decision per file

Exactly one option carries the `(chosen)` mark. A second `(chosen)` means
that two decisions share a file, so split them. Run this mechanical check
before you commit:

```bash
grep -c '(chosen)' <the-adr>.md    # 1, never more
```

An ADR lists 2–4 options. Include the alternatives that a reader would
otherwise propose. Drop any option invented to look thorough. Each option gets
2–4 bullets.

## If your work order contains the design spec

Work orders often arrive as "here are the locked decisions plus the
implementation specifics: write the ADR, then build it." Do not transcribe
the spec. The ADR gets the decision and its rationale. The specifics go to
DESIGN.md and PLAN.md in the same docs commit. If the work order says one ADR
must "also cover" a second, separable choice, write two ADRs and say so in
your report.

## Status convention

- The status is `Proposed` until the code implements the Decision, and the
  PR that completes the code sets `Accepted` in the ADR and in its index
  row.
- ADRs are immutable once accepted. To reverse one, write a new ADR with a
  `Supersedes: NNNN` line under its status, and change the old ADR's status
  to `Superseded by NNNN`, where NNNN is the new ADR. Nygard's format,
  adr-tools, and MADR all put the pointer on the old ADR. Omit the
  `Supersedes` line from an ADR that replaces nothing.
- A new ADR that reverses only part of an old one leaves the old status
  as is, and adds a `> **Superseded in part** by NNNN` note under the
  old header. Add that note only when the new ADR rules the opposite of
  part of the old decision. A clause that only loses its subject is no
  reversal: leave the old ADR as is, and name the clause in the PR
  reviewer notes.

## Update the index

If the directory has a `README.md` index, add a row for the new ADR. For a
grouped directory, also make sure that the top-level `docs/decisions/README.md`
links the group.
