---
name: adr-retrospective
description: >-
  Reconstruct the pre-ADR architecture of a project as a
  0000-foundational ADR group, from source, git history, and docs. Use
  when a project adopts ADRs after its first design decisions.
---

# Retrospective ADRs — foundational decisions

Use this skill when a project has adopted ADRs but has no record of the
decisions made before they existed. The output is a `0000-foundational/`
directory that contains one ADR per significant architectural decision.
`0000` is the group's own number. It names the umbrella decision that the
group stands for: the project's pre-ADR architecture, taken as one whole. Its
member ADRs continue the global sequence from `0001`.

## Process

### 1. Research (do not write yet)

Read in parallel:

- Project README and any design/philosophy docs
- Core source files (entry points, base classes, protocols, key abstractions)
- `git log --oneline --reverse | head -30`: what shipped first
- `git show <initial-commit> --stat`: what the initial design looked like
- Existing ADRs, if any: note what they already cover

Look for decisions in these categories:

- **Schema / data model**: how users declare structure
- **Priority / resolution**: how conflicts between sources are resolved
- **Type contracts**: what values flow between components
- **Namespace / addressing**: how keys are located
- **Dependency policy**: what is mandatory vs optional
- **Interface style**: ABC, Protocol, duck typing
- **Sharing pattern**: singleton, DI, explicit passing
- **File/config format**: section conventions, environment support

Stop when each of these categories has a candidate or a note that the
project has none.

### 2. Propose the list

Present the candidates grouped by fundamentality, most foundational first.
Give each candidate one sentence on what was decided and why it matters.
Ask the user which candidates to include, and confirm the order before you
write.

### 3. Write the ADRs

The directory is `docs/decisions/0000-foundational/`. Create it if it is
absent.

File naming follows the `adr-write` skill, File naming. Members of group
`0000` start at `0001`.

Each file follows the `adr-write` skill, File format. For foundational ADRs,
the Status is `Accepted`, and the Date is the approximate date from git
history.

Write a README.md in the same directory:

```markdown
# 0000 — Foundational decisions

Decisions made before <project> adopted Architecture Decision Records.
Reconstructed from source, git history, and project documentation.

| # | Title | Status |
| - | ----- | ------ |
| [0001](0001-filename.md) | Title | Accepted |
```

### 4. Update the ADR index

If a top-level `docs/decisions/README.md` exists, add a row for `0000`
that names the member range:

```markdown
| [0000](0000-foundational/) | Foundational (components 0001–0008) | Accepted |
```

Land the index row in the commit that adds the directory, or as a `fixup!`
of that commit before merge.

### 5. Surface to users and future Claude sessions

- Add a brief ADR section to the project README that links to
  `docs/decisions/`
- Create or update `CLAUDE.md` at the project root with:
  - Where ADRs live and the directory conventions
  - Any project-specific ADR guidance (status values, directory name).
    Numbering belongs to the `adr-write` skill, File naming.

## Notes

- Pragmatic and workaround decisions are worth recording. Note the intent
  separately from the current state, and flag a planned removal.
- Order by fundamentality: decisions that others build on come first.
- Dates can be approximate. Use the earliest relevant commit date.
- Keep rationale honest. "This was done out of frustration with the
  type-checker" is more useful than a post-hoc justification.
