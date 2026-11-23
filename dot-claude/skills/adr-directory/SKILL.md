---
name: adr-directory
description: >-
  Plan a grouped ADR directory (NNNN-topic/ with REQUIREMENTS.md, optional
  PLAN.md, and per-decision ADR files) for a major PR, feature, or migration.
  Use before writing production code on a significant refactor. Per-ADR file
  format comes from the adr-write skill.
---

# Feature ADR planning

Use this skill when a PR involves multiple architectural decisions, a
multi-phase implementation, or work that future contributors need to
understand. The output is a `docs/decisions/NNNN-topic/` directory that
becomes the single source of truth for what was needed, what was decided,
and how it was sequenced.

## When to use

- Multi-decision PRs where reviewers need context for each diff
- Migrations of an API or a framework. A build-system migration is tooling
  and takes no ADR (`adr-write`, Scope).
- Refactors that deprecate a public interface
- Any PR where "why" is not obvious from the diff alone

**When not to use:** a change with a single decision gets a flat,
globally-numbered `docs/decisions/NNNN-decision.md`, with no group
directory and no group README. Groups exist to organize large changes
that require multiple component decisions. Count the decisions before
you create the directory.

## Directory structure

```text
docs/decisions/NNNN-topic/
├── README.md          — index of all planning docs and ADRs; optional AI disclosure
├── REQUIREMENTS.md    — testable acceptance criteria
├── DESIGN.md          — the specification: schemas, formats, formulas, layouts
├── PLAN.md            — commit-by-commit implementation sequence (complex PRs)
└── NNNN-decision.md   — one ADR per significant decision (globally numbered)
```

| Question it answers | Home |
| ------------------- | ---- |
| What must be true when this is done? | REQUIREMENTS.md |
| Which way did we go, and why not the alternatives? | the ADR |
| What does the thing look like: fields, formulas, paths, grammar? | DESIGN.md |
| In what order do we build and commit it? | PLAN.md |

An ADR *names* a choice, and DESIGN.md *specifies* it. Where an ADR needs
detail to be intelligible, show the minimum and link DESIGN.md.

`DESIGN.md` and `PLAN.md` are optional. Omit them for straightforward
PRs. Include DESIGN.md when spec detail would otherwise land in the
ADRs. Include PLAN.md when the implementation spans multiple phases or
when commit order matters for reviewers.

## Phase 0: decisions before code

Always lock the decisions before you write production code. Every subsequent
commit can then reference an ADR by number. Reviewers read the "why" once,
and the diffs stay small.

Suggested Phase 0 commit sequence:

1. `docs: add REQUIREMENTS for <topic>`: acceptance criteria first
2. `docs: add ADRs for <topic>`: one decision per file
3. `docs: add DESIGN and PLAN to <topic> ADR directory`: planning docs

Write REQUIREMENTS before the ADRs, so that each decision answers a stated
requirement. Open DESIGN.md at the same time as the ADRs, not after them. An
ADR written when no other document exists absorbs everything.

## README.md

```markdown
# NNNN — <Topic>

<One-paragraph summary of the PR's goal.>

Branch: `<branch>` — Issue: #NNN

## Planning docs

| File | Purpose |
| ---- | ------- |
| [REQUIREMENTS.md](REQUIREMENTS.md) | Testable acceptance criteria |
| [DESIGN.md](DESIGN.md) | The specification |
| [PLAN.md](PLAN.md) | Commit-by-commit implementation sequence |

## ADRs

| # | Title | Status |
| - | ----- | ------ |
| [NNNN](NNNN-title.md) | Title | Proposed |
```

Add an AI disclosure block if the ADRs were drafted with AI assistance
and the project has a policy (or if it is an open-source community project):

```markdown
## AI assistance disclosure

The planning documents and ADRs in this directory were drafted with the
assistance of <assistant>. The author reviewed, tested, and
takes full responsibility for all content.
```

## REQUIREMENTS.md

REQUIREMENTS.md holds the formal acceptance criteria. Each requirement gets an
`Rx` identifier, so that PLAN.md and commit messages can reference it.

```markdown
# <Topic> — Requirements

> Author: <name>
> Date: YYYY-MM-DD
> Branch: <branch>
> Issue: #NNN

## Purpose

<One paragraph: what problem this PR solves.>

## Requirements

### R1 — <Short name>
<What must be true when this is done. Testable.>

### R2 — ...

## Success criteria

- [ ] Specific, verifiable outcome
- [ ] CI green on the final commit
```

## PLAN.md

PLAN.md holds the commit-by-commit sequence. Organise complex work into
phases. Each phase has a goal, a list of commits (with files and rationale),
and a verification checklist. Reference ADRs and requirements by number.

```markdown
# Implementation Plan — <topic>

Branch: `<branch>` — Issue: #NNN

## Phase 0 — Pre-work (no code; decisions only)

Goal: lock open questions before writing production code.

### Commits
1. `docs: add REQUIREMENTS for <topic>`
2. `docs: add ADRs for <topic>`
3. `docs: add DESIGN and PLAN to <topic> ADR directory`

### Verification
- All ADRs answer their question with Context → Decision → Options →
  Rationale → Consequences.
- No build artifacts touched; CI still green.

## Phase 1 — <Name>

Goal: <one sentence>.

### Commits
1. `<type>: <subject>`
   - Files: <list>
   - Why: references ADR NNNN / R1.

### Verification
- <Specific check command or manual step.>
- CI status: <green / expected failures and why>.
```

## Individual ADRs

Numbering and file names follow the `adr-write` skill, File naming. The
group README opens by stating the umbrella decision that its number names.

Each ADR file follows the `adr-write` skill, File format.

A sub-ADR directory may itself contain further sub-directories when a
decision branches into a cluster of related sub-decisions. No limit to the
nesting depth exists. Nest wherever grouping aids clarity.

```text
docs/decisions/NNNN-topic/
├── README.md
├── REQUIREMENTS.md
├── PLAN.md
├── 0009-first-decision.md
├── 0010-second-decision.md
└── 0011-complex-decision/        ← sub-ADR becomes its own group
    ├── README.md
    ├── 0012-sub-decision-a.md
    └── 0013-sub-decision-b.md
```

Status convention: `/adr-write` ("Status convention") holds the rule for
`Proposed` and `Accepted`. Read it before you set or change a status. Use
the present tense in Decision, because the section describes what the branch
implements, not a final verdict.

## Updating the top-level index

Add a row to `docs/decisions/README.md`:

```markdown
| [NNNN](NNNN-topic/) | <Topic> (components NNNN–NNNN) | Proposed |
```
