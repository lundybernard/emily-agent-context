---
name: writing-for-agents
description: Sets the rules for writing documents agents consume. Use when creating or editing SKILL.md, CLAUDE.md, CLAUDE.local.md, AGENTS.md, agent definitions, or output styles — any agent context file.
license: MIT (see LICENSE)
metadata:
  source: https://github.com/mattpocock/skills/tree/main/skills/productivity/writing-for-agents
  upstream-commit: 321658273c
---

# /writing-for-agents

This file is the reference for writing any document an agent consumes: a skill,
an `AGENTS.md` or `CLAUDE.md` file, or a document that a pointer reaches. The
same levers make each one predictable. Here, predictable means that the agent
takes the same _process_ on every run, not that it produces the same output.
This skill serves the agent that decides the content of a context file. An
agent that applies a specified edit does not need it.

When the document is a `SKILL.md` file, also read
[`SKILL-MECHANICS.md`](SKILL-MECHANICS.md). It holds the skill-only rules,
which this file does not repeat: the frontmatter fields and the description
shape of every skill, the invocation choice, and router skills. When the
document is a `CLAUDE.md`, `CLAUDE.local.md`, or `AGENTS.md` file, an agent
definition, an output style, or a project skill, read
[`FILE-TYPES.md`](FILE-TYPES.md) for what loads it and when.

Review a draft against these checks, and finish when each one passes. Each
check names a term that the body defines, and the body holds the rule.

1. **Context pointers**: one trigger per branch.
2. **Progressive disclosure**: each branch finds what it needs in the file or
   one link away.
3. **Completion criterion**: each step ends on a checkable one.
4. **Positive** target and **teleological** reason: each rule states both.
5. **No-ops** and the **cache**: no line restates a default or the environment.
6. **Single source of truth**: no two lines disagree.

## Context pointers

A **context pointer** is a reference in the agent's context. It names material
outside the context and encodes the condition for reaching that material. A
skill's description is a context pointer, and so is a line in `AGENTS.md` that
names a document. The _wording_ of the pointer, not its target, decides when
the agent reaches the material and how reliably. A must-have target behind a
weakly worded pointer is a variance bug. Sharpen the wording first, and inline
the material only if sharpening fails.

A pointer states what the material is, and it lists the **branches** that
trigger reaching it. A branch is a distinct case that the document handles.
Every word of an always-loaded pointer costs load on every turn, so a pointer
earns even harder pruning than the body:

- **Front-load the leading word**: the pointer is where the leading word does
  its triggering work.
- **One trigger per branch.** Synonyms that rename a single branch are one
  branch written twice, so collapse them.
- **Cut identity the body already carries.**

## The two loads

Every document and pointer you add spends one of two budgets:

- **Context load** is the cost of always-loaded material, such as an
  `AGENTS.md` line or a skill description, on the agent's context window. This
  material spends tokens and attention on every turn, whether or not it fires.
- **Cognitive load** is the cost on the human, who must know which documents
  exist and when to reach for each. Cognitive load is the price of human
  agency, not a cost to minimise. Spend it where human judgement matters, and
  remove it elsewhere.

Material that the agent reaches only through a pointer escapes context load, at
the price of the pointer's own line. Material with no pointer at all rides
entirely on cognitive load.

## Information hierarchy

A document holds two content types. **Steps** are the ordered actions that the
agent performs. **Reference** is the definitions, rules, and facts that the
agent consults on demand. A document can be all steps (a recipe), all reference
(the rules of a review, or this skill), or both. The core decision is where
each piece sits on the **information hierarchy**. The hierarchy is a ladder,
ranked by how immediately the agent needs the material:

1. **In-file step** is the primary tier: what the agent does, in order.
2. **In-file reference** is often a flat peer-set, such as every rule of a
   review on one rung. A flat peer-set is a valid arrangement, not a smell.
3. **Disclosed reference** sits in a separate file. A context pointer reaches
   it, and the agent loads it only when the pointer fires. The file is a
   sibling in the same folder or an external reference, which lives anywhere
   and which any document can point at.

If you push too little down, the top bloats. If you push too much down, you hide
material that the agent needs.

Below the ladder sits **enforcement**. An agent follows prose nearly every
time, not every time. A rule that must hold on every run belongs in a hook, a
permission rule, or a test. For most events, a Claude Code hook reaches the
agent only through its JSON output, such as `additionalContext`, or through
stderr with exit code 2. Claude Code writes the plain stdout of those events to
the debug log, where the agent never sees it.

**Progressive disclosure** is the move down the ladder, out of the main file and
behind a pointer, so that the top stays legible. Branching is the cleanest
disclosure test. Inline what every branch needs, and push behind a pointer what
only some branches reach. In a document with steps, in-file reference that
belongs in a disclosed file buries them, so disclosure is a variance lever
first, and a token saving second.

Link every disclosed file directly from the main file, one level deep, so that
the agent holds every pointer it needs. Give a reference file over 100 lines a
contents list at its top, so that a partial read still shows its whole scope.
Put the instructions that matter most near the top of a skill, because after
compaction Claude Code keeps at most the first 5,000 tokens of each invoked
skill. Claude Code does not re-read a loaded skill, so write its rules as
standing instructions.

**Co-location** is the within-file companion: the ladder decides _how far down_
a piece sits, and co-location decides _what sits beside it_. Keep the
definition, rules, and caveats of a concept under one heading, not scattered, so
that reading one part brings its neighbours with it. Scattering is distinct from
duplication: duplication repeats one meaning in two places, and scattering
fragments one meaning across many places.

**Sprawl** is the failure mode here. A sprawling document is too long, even when
every line is live and unique. Attention thins across the excess, and every
extra line is one more line to keep relevant. The cure is the ladder: disclose
reference, and split by branch or by sequence, so that each path carries only
what it needs. The Claude Code docs give two numbers that mark where to look:
about 200 lines for a `CLAUDE.md` file and 500 lines for a `SKILL.md` body. A
file past its number needs a disclosure pass. Each cut names its no-op,
duplicate, or stale line, because a line count names no line.

## Steps and completion criteria

Every step ends on a **completion criterion**: the condition that tells the
agent the work is done. Two properties make the criterion a lever:

- **Clarity**: can the agent tell done from not-done? A vague bound
  ("understanding reached") invites **premature completion**: the agent ends
  the step early, because the visible steps still ahead, the **post-completion
  steps**, pull attention to _being done_. **Sharpen the bound first**, because
  that fix is local and cheap. Only if the bound is irreducibly fuzzy _and_ you
  observe the rush, hide the later steps by splitting the sequence. Hiding
  works only across a real context boundary: a hand-off or a subagent that
  starts fresh. A fork or an inline call keeps the later steps in context.
- **Demand**: how much the criterion requires. "Every modified model accounted
  for" forces thorough work, and "produce a change list" does not. Demand is
  not bound to steps: "every rule applied" sets an exhaustive bar for a body of
  flat reference, just as "every step done" does for a sequence. An exhaustive
  bar also needs a stop: when every item is accounted for and checked, the
  agent stops and reports.

The strongest criteria are both checkable and exhaustive.

## When to split

Splitting one document into two spends one of the two loads, so split only when
the cut earns it:

- **By sequence**: split a run of steps under the conditions that Clarity
  gives above. Watch for the reverse. Merging sequences puts the later steps in
  view of each step, and that invites premature completion.
- **By invocation**, skill-specific: see
  [`SKILL-MECHANICS.md`](SKILL-MECHANICS.md).

## Leading words

A **leading word** is a compact concept that already lives in the model's
pretraining. Examples are _lesson_, _fog of war_, and _tracer bullets_.
Repeated as a token, never as a sentence, a leading word anchors a whole region
of behaviour in the fewest tokens, because it recruits priors that the model
already holds. A word that you coin recruits no priors, so it works only if you
define it clearly, and you pay in definition tokens. Reach for an existing word
first. Use the same word in your prompts, your documents, and your codebase, so
that a pointer that carries the word triggers reliably.

Hunt for chances to refactor with leading words. A triad spelled out at three
sites, such as "fast, deterministic, low-overhead", collapses into the single
token _tight_, and so does a pointer that spends a sentence on one idea.

**Negation** is the failure mode beside this lever. A bare prohibition names
the unwanted behaviour and leaves the target open. A prohibition against a
failure that the model does not make can pull the model toward that failure.
Prompt the **positive**: state the target behaviour ("write one-line
comments"). Keep a prohibition when its failure recurs on the model that loads
the file, or when it encodes a real constraint. Then name the specific
behaviour, pair it with the target, and give its scope and reason: "ask before
you delete files, because a delete cannot be undone", not "never delete files".
A prohibition that already names its behaviour and carries its target and
reason is correct as it stands. Leave its wording alone, because a rewrite of a
correct rule is churn that can lose a condition.

Write each rule at normal volume. Capitals and `IMPORTANT` make the agent
over-apply a rule. When the agent keeps missing a rule, shorten the file or move
the rule down to enforcement first. Emphasis is a tested fix for one rule that
the agent still underweights after that: add it to that rule only, and keep it
when a probe shows that it fixes the miss. A rule with exceptions states them,
so that the agent knows where the rule stops.

## Examples

An example of output is the strongest signal in a document. The agent
reproduces its length, tone, structure, and literal values, and it can
follow the example over the prose beside it.

- **A fixed shape**, such as a format, a header line, a schema, or a
  layout: show one template, as the only instance of the shape in the
  document. A template pins a shape more reliably than a description.
  Write a placeholder such as `<issue-number>` for each value that changes
  per use, so that the agent fills each slot from the task at hand. When
  the source material supplies a literal sample, turn that sample into the
  template, because the agent copies a sample value that it can see. The
  illustrative label belongs to the known-target case only.
- **A known target that prose describes poorly**, such as a voice, a
  style, or a method: give three to five examples, labelled illustrative,
  that differ in everything except the target. The variation shows the
  agent which features carry the target.
- **Open-ended work, where the agent finds the solution**, such as a
  design, an analysis, or a fix: state the goal, the constraints, and the
  check, and leave the example out. An example narrows the agent to the
  solution in the sample. When a run shows a failure that persists after
  you sharpen the prose, add one example and the reason that it is
  correct, so that the agent takes the reason with the surface.

Disclose an example that only some branches need, because each example
spends tokens and attention every time the file loads.

## Pruning

- Hunt **no-ops** sentence by sentence. A no-op is an instruction that the model
  already obeys by default, so it pays load to say nothing. The test asks
  whether the sentence changes behaviour against the default. The test is
  model-relative, not reader-relative. Grade it against the weakest model that
  loads the file, because that model sets the lowest default. Two people who
  disagree about a no-op disagree about the default. They settle it by running
  the document in a fresh context, which holds none of the writer's intent, and
  not by debate. When a sentence fails the test, delete the whole sentence
  rather than trim words from it.
- The no-op test also grades leading words. A word too weak to beat the default
  is a no-op, so delete it. An intensifier such as _be thorough_ is a no-op
  too, because the effort setting controls depth. Keep scoped finishing text
  that names an observed early stop and the action to take instead, because it
  targets a failure, not depth.
- Keep each meaning in a **single source of truth**: one authoritative place, so
  that a change to the behaviour is a one-place edit. **Duplication** puts the
  same meaning in more than one place. It costs maintenance and tokens, and it
  inflates the prominence of a meaning on the ladder past its real rank. A
  leading word is not a duplicate: it repeats a token on purpose, never the
  meaning.
- The bar for duplication depends on the load. In always-loaded text, a
  duplicate costs tokens on every turn, so remove it. In a body that loads on
  demand, a duplicate is a defect only when the copies disagree or one goes
  stale. Two files that rule differently on one point are the worst case: the
  agent can follow either one.
- A context file meant for sharing holds only what is true on every reader's
  machine. Personal names, account names, machine paths, and private project
  names go in a private overlay that the shared file does not need, so that the
  shared file works for a second reader as it stands.
- A rule's rationale is **teleological**: the effect that the rule produces or
  the failure class that it prevents ("breadcrumb values, because they state
  their role"), and its scope. The rationale is never **genetic**: the
  incident that the rule descends from ("X broke this one time"), or a receipt
  that names the project and the file where the rule was proven. A teleological
  reason helps the executor apply the rule to new cases. A genetic reason
  persuades a skeptic who is not the reader. A context file holds **facts** and
  pointers to the record. Provenance, events, dated states, and issue lists go
  to the record outside the document, such as the repository's issues, its git
  history, or a lessons log, where a future session can re-check them and they
  cannot go stale inside a rule.
- The **environment** is a source of truth too: `package.json` scripts, config
  files, the directory layout, and `--help` output. A document that restates the
  environment is a **cache**, a copy of a lookup. A cache earns its load only
  when the lookup is expensive. Cache what the agent cannot find by looking: the
  unwritten convention, the reason behind a choice, the gotcha that no config
  file shows. Leave the one-file and one-command lookups to the environment,
  where they cannot go stale.
- Check every line for **relevance**: does the line still bear on what the
  document does? A line loses relevance in two ways. It never bears on the task,
  as with mere exposition or a branch that belongs in a disclosed file. Or it
  goes stale as the behaviour or the world that it describes changes. Without a
  pruning discipline, stale layers settle as **sediment**, because adding feels
  safe and removing feels risky.
- When the model changes, run a no-op pass, not a rewrite. Remove each
  correction and each caution in a scratch copy, run a probe that exercises its
  purpose on the new model, and delete it only when the failure does not
  appear. A preference or an environment fact does not age with the model, so
  the pass leaves it alone.
