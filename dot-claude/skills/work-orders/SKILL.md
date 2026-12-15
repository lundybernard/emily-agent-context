---
name: work-orders
description: >-
  Supplies the riders that a work order pastes word for word and the lenses
  that a review order names. Use when writing an order for a subagent — an
  Agent dispatch or a SendMessage follow-up.
---

# /work-orders

A rule that lives only in material the agent does not load does not
transfer. A rule pasted verbatim into the order transfers, and a paraphrase
weakens the transfer. "Agent definitions" in `FILE-TYPES.md` of
`/writing-for-agents` lists what a subagent loads.

Two standing rules govern what rides:

- **A rider carries a rule that the receiving agent does not load.** For a
  rule that lives in a skill, an order to an agent on the strong agent model
  or the main-thread model commands the load and names the section, and it
  does not copy the rule. An order to a smaller model (the mid agent model
  or the small fast model) carries the rule itself, pasted word for word
  from its home.
- **Mechanics stay in their skills.** A rider or a pasted rule carries the
  rule alone, and the skill carries the format, idioms, and worked detail.
  Order the agent to load `/commit-message`, `/pr-crafting`, `/adr-write`,
  `/adr-directory`, `/python-style`, `/tdd`, `/test-driven-refactor`. The
  order commands the load, so the mechanics arrive without a copy.

Riders name checkable standards, not adjectives: "the ASD-STE100
register" is gradeable, and "be concise" is not.

CLAUDE.md "Model budget delegation" decides who to delegate to and how to
review a run, and this skill decides what the order says. Name the agent
type, and let its definition in `~/.claude/agents/` carry its own process.

**Describe the assignment in the dispatch.** Every Agent dispatch sets
`description` to the assignment alone, with no agent-name prefix, because
the agent panel prints the agent type on each status row.

## Write the order

1. **Shape.** Name the artifact, and mirror the requested shape.
2. **Altitude.** The artifact mirrors the altitude of its order: hand
   the writer the decision, not the spec. Attach implementation detail
   only under a heading that names its destination file.
3. **Riders.** Paste every rider below whose condition holds, word for
   word. For each skill rule that the task demands, command the load and
   name the section: "Code orders" and "Test orders" name the sections for
   code and tests. An order to a smaller model also carries that rule,
   pasted word for word from its home.
4. **Lenses.** A review or audit order lists its lenses by name. A
   reviewer given no list invents one and reports whatever it happens
   to notice.
5. **Recon.** Name the starting pointers (files, branches, commands)
   and let the agent gather the rest. Confirm that each file the order
   tells the agent to read exists and that the task needs it: a missing
   file sends the agent searching, and a file that the task does not need
   fills its context.
   Before an order cites a line or names a defect in a repo that has a
   remote, run `git fetch` and confirm the text on `origin/<default>`. For
   any other file, read the current text. A stale clone, or a summary from
   before a merge, misleads every reader downstream.
6. **Verification.** Name the exact command the agent runs and the
   output it reports back. "Run the tests" leaves the gate to the
   agent's judgment. A lint gate is a clean result on each file that the
   change edits, never a comparison with the base, because a comparison
   passes a file that the base left red.
7. **Exemplars.** Pick an exemplar whose call site has the shape of the
   new code, such as a value decoded at construction, a property derived
   on read, or a module function, and state in one line of the order why
   it fits. An exemplar that only shares the topic pulls the new code into
   the wrong shape. Read any file that the order points at as an example,
   and confirm that it is clean before the order ships.
8. **Schematic examples.** An example inside an order uses an
   angle-bracket placeholder for every per-use value and carries no
   illustration from conversation; the Examples section of
   `/writing-for-agents` owns the placeholder rule and its reason.

Done when every rider whose condition holds stands in the order word for word,
every skill rule that the task demands has its load command and its section
name, an order to a smaller model also holds the text of each such rule, every
review or audit order names its lenses, the order names its verification
command, and every cited line, file to read, and exemplar is checked.

## Universal riders

**Deliverable shape**: a survey or research order, and every order to a
smaller model.

> Mirror this deliverable shape exactly. A survey request returns a
> survey; tailoring to our setup is a short secondary section, never the
> report's frame.

**Repo context files**, **Bounded search**, and **Web conduct**: an order
to a smaller model only. Paste the text of `universal` that holds the
rule. From "Environment", paste the context-file bullet when the work
happens inside a repo, and the search bullet when the task sweeps a large
tree. Paste the whole "Web conduct" section, with its lead line, when the
task reads from the web.

**Durable-artifact scope**: every order that writes durable text. Durable
text is code comments, docstrings, docs, ADRs, fixtures, commits, and PR
prose.

> Every durable artifact reads as if this repo is the whole world. It
> carries no other-project names, no system specifics (usernames, machine
> paths, shared-checkout arrangements, host clock settings, file ownership
> between local users), and no names of the owner's personal content. State
> the configuration and its rationale on their own terms; describe
> environment hazards generically. Precedent-source detail belongs in
> your report, not in the artifact.

**Gate verification**: every order that names a test or lint command.

> Run each gate unpiped, or redirected to a file, and capture `EXIT=$?` on the
> line after the command, in the same shell call. Report the exit code with
> each gate, and quote summary lines from the saved file, never from a
> filtered pipeline. Read each exit code before the next step, and commit in
> a later call than the gates.

**Order feedback**: every order, as its last paragraph, an order that a
subagent writes included, such as The Engineer's order to The Reviewer.
The agent that wrote the order reads the feedback and improves its next
order of that kind.

> End your report with a short section "Order feedback": what cost time,
> what this order did not supply, and what you read or did that the task
> did not need. Write "none" for an item with nothing to report.

## Engineer orders

Every order to The Engineer states its difficulty, its planned commit
count, its cut, and its tool-call cap. The cut is the token target that
the order gives the agent. Rate the difficulty from the order text:

- **LOW**: the order fixes the change or the procedure in full.
- **MEDIUM**: the order gives the design, and the agent writes new code
  inside it.
- **HIGH**: the order leaves a design open, states unknowns, or spans a
  new subsystem, three or more modules, or several features.

| Difficulty | Cut | Ceiling |
| --- | --- | --- |
| LOW | 150k–225k | — |
| MEDIUM | 250k–300k | 450k |
| HIGH | 250k–350k | 450k |

- **LOW**: batch 3–4 LOW tasks of one repo into one order. Do not pad one
  task.
- **MEDIUM**: one feature per order. Join a small fix round to the next
  piece of the same branch. Split above about 15 planned commits.
- **HIGH**: a design read first, then one build order per milestone of at
  most about 15 commits.

Set the cap from the cut: cap ≈ (cut − 57k) / g, where g is the context
growth per tool call of the order kind:

| Order kind | g |
| --- | --- |
| Fix LOW | 2.6k |
| Build LOW | 3.5k |
| Fix MEDIUM | 3.7k |
| Build MEDIUM, HIGH | 4.2k |

The budget sets g, so these constants hold for orders sized by this rule. The
sizes spread the fixed start-up cost of each order over enough commits,
and they hold until a trial revises them.

## Code orders

Name the language skill to load (`/python-style` for Python). That skill
supplies the runner, layout, and idioms.

Every code order commands the load of `/software-engineering` and `/tdd`,
and names at least three sections: "Named intermediates" and
"Demand-driven objects and isolated tests" in the first, and "Refactor
discipline" in the second.
`universal` ("Register: ASD-STE100") holds the register of code prose. An
order to a smaller model pastes each named section word for word.

## Test orders

An order that writes or edits tests commands the load of `/tdd` and of the
language skill. It names at least the `/tdd` sections "Core", "N-loop",
"Red commits", and "Suite layout", and the reference
`software-engineering/references/unit-test-idioms.md` with the idioms file
of the language skill. An order to a smaller model pastes the sections that
the task needs, word for word from those files.

## Commit and PR orders

- Git process: order the agent to load `/git-workflow` alongside
  `/commit-message`. It owns signing and where git runs, and it carries
  the pointers to both message format and branch history.
- Commit messages: order the agent to load `/commit-message`. It owns
  header format, subject and body mechanics, the no-body default, and
  the `Assisted-by` trailer. Give the agent its agent name for the
  bracket. The model id is the bare ID from the agent's own system
  prompt, as `/commit-message` defines it. Never write one into the order,
  because the alias in the agent definition floats and the main thread
  cannot know what it resolved to.
- Branch history, ordering, and fixups: order the agent to load
  `/pr-crafting`. An order that drafts a PR names its stage "Ready for
  review", which holds the shape of the PR body.
- State who runs `git commit` for this project. Projects differ, and the
  agent cannot infer it.
- Name the individual lint and format tools that the agent runs. An order
  never tells an agent to run `pre-commit` or `prek`: universal
  `## Standing rules` holds the ban and its one lift.
- An order that needs GitHub data names the read-only `gh` fallback
  (`gh pr view`, `gh api` GET). A provider incident can leave a subagent
  with no MCP tools and no error.

**Neutral phrasing**: every order doing mutation-testing work.

> Do not phrase mutation work as killing or dead mutants in branch
> names, commits, or PR prose. Use neutral terms: improve mutation
> coverage, resolve surviving mutants, mutant caught. Tool-internal stat
> names are fine when quoting tool output.

**History rewrite**: every order that rewrites published history.

> Before touching HEAD, write the plan of record: every target parent
> hash and every branch tip, in order. Execute against the written plan.
> Run each step as its own command. Post a rewrite or rebase comment
> only on a PR a human has already reviewed; an unreviewed PR carries no
> comment history, and its body alone reflects the current state.

## Review and audit orders

The order carries three things:

1. **Named standards.** List the skills to load and the reference files
   that hold the rules. "Follow our conventions" is not a standard.
2. **Named lenses.** List the dimensions to check by name, from the
   lens lists below.
3. **Independence.** An agent other than the one that wrote the work
   reviews it.

`The Reviewer` reviews a diff or a branch: code, tests, or commits. The
first line of the order names its level. The level decides the model, and
the model decides the shape of the order (the first standing rule above):

- **In-cycle review**: The Engineer orders it at the pin, the mid agent
  model. It leaves out "Final review lenses".
- **Final review** and **outside PR review** (a PR that someone else
  wrote): the main thread orders each with `model` set to the strong agent
  model.

`CLAUDE.md` ("Model budget delegation") and the definition of The Engineer
say when each level runs.

### Test review lenses

- import isolation
- state-versus-interaction layering: the test asserts the unit's own
  outputs
- self-referential assertion: an expected message or name is a literal
  in the test, not the module's own constant
- mock spec coverage and `autospec`
- passive mock: every mock does a job; the test asserts its calls, the
  mock blocks a side effect, or the mock carries the attributes that the
  code under test reads
- fixture values are breadcrumbs: a value names its role in the test,
  never a realistic value that explains nothing
- disk I/O inside a unit suite
- suite-layer placement
- subTest grouping instead of variant methods
- shared base TestCase or mixin in place of a fixture function
- three-phase shape: the call under test bound to a name, never nested
  inside an assertion
- multi-stage setup: a test that calls the code under test to reach its
  starting state, instead of assigning the cached state directly
- production code changed only to serve a test
- non-call cluster: `assert_not_called` pins repeated across sibling
  tests, the mark of one sequence duplicated across its callers

### Code review lenses

- demand-driven object against procedural drift
- code-prose register
- durable-artifact scope
- naive-first and YAGNI: generality that nothing needs yet
- reuse: new code that duplicates code the repo already holds
- simplification: a shorter form with the same behaviour
- efficiency: work that the change repeats or does without need
- altitude: logic at the wrong layer
- named intermediate held in a local instead of a sibling property
- public surface wider than its consumers read, or the plain noun on an
  intermediate instead of on the finished value

### Final review lenses

- requirements met: the change meets each requirement and settled
  decision that the order states
- Conventional Commits header: scope slot empty except `(RED)` on a
  red commit, summary in lowercase, subject naming the concrete thing
  changed
- commit body earns its place, and adds only what the diff does not already say
- `Assisted-by` trailer present, its model id bare of any context-window
  suffix
- lint pass first: each file that the branch edits and that fails our lint
  on the base has its lint pass in a `lint:` commit ahead of the change
  (`/pr-crafting`, "Baseline")
- durable-artifact scope
- PR body short: a bullet per logical change, one line of verification,
  reviewer notes

### ADR review lenses

- one chosen option per file
- detail rubric: anything the code would state more simply does not
  belong
- group directory versus flat file matches the decision count
- implementation spec absent, and living in the design document instead

## ADR orders

Count the decisions before you order ADR authorship. Hand the writer the
decision and its rationale, never the implementation spec, and order the
load of `/adr-write`, or of `/adr-directory` when the writer creates a
group.

## Research and experiment orders

**Experiment integrity**: every order that runs a dogfooding or
evaluation trial.

> Every fallback to reading the source is a finding, not a failure. Take
> it freely and log it.

Withhold from the order the facts that you verified yourself. An order
that carries the answers contaminates the sample. An agent graded on
success hides the workarounds, and those workarounds are the data.

An order that searches upstream history (`git log -S`, `-G`) names a full
clone and its expected size. A `--filter=blob:none` clone fetches each blob
on demand and stalls the search.

## If a launch is blocked

First class the denial from its text, because the two classes take
opposite responses.

- **Operation denial**: the harness refuses what the task does, such as
  an action that needs the user's consent. Stop and ask the user. Never
  split the task into smaller steps or route it through another agent to
  get it through, because only the user's consent lifts the refusal.
- **Packaging denial**: the harness misreads how the brief describes a
  permitted task. Rewrite the brief: state constraints neutrally, link to
  the files instead of describing the hazard inline, and split a compound
  shell sequence into small single-purpose commands. Then relaunch.

Two tests tell the classes apart:

1. The denial text names an effect that the action itself has
   (`<effect>` on `<target>`) or a consent that the session lacks: an
   operation denial. It names a property of the brief or the command
   (its length, its wording) or a hazard that the brief describes: a
   packaging denial. A described hazard counts as packaging only when
   the action itself does not have that effect.
2. State the action in one plain sentence. When that sentence still
   describes what the denial names, the denial is of the operation, and
   no rewrite changes it.

When the tests leave the class open, ask the user. A refused command that
a subagent hands back (`universal`, Standing rules) takes the same
classing.
