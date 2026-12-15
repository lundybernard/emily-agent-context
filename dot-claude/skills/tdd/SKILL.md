---
name: tdd
description: >-
  Drives a code change test-first: an outside-in loop per test layer, one
  requirement at a time with the simplest implementation first, layers and
  suites, red commits, and refactor discipline. Use when you write new code,
  fix a bug, develop existing code in increments, or make a small refactor
  that the existing tests prove.
---

# /tdd

## Core

Work red, green, refactor (Beck, "Test-Driven Development: By Example"),
outside-in through the double loop (Freeman and Pryce, "Growing
Object-Oriented Software, Guided by Tests"). This skill holds what goes beyond
those sources. Drive one requirement per cycle, and never bundle requirements.

This skill serves new code and incremental development. A refactor PR runs
`/test-driven-refactor` instead (`/pr-crafting`, "Kind of PR"). That section
also holds the case of a small refactor.

**YAGNI** (scope): build only what a failing test demands. YAGNI governs what
you do not add. It is distinct from naive-first, the implement step, which
governs how simply you green what you do add.

---

## Suite layout

The layers run from outermost to innermost. Each layer is a gate: a stage runs
only if the earlier stage is fully green. A project adds a suite only when it
has tests of that kind, and never all of them by default. The suite names are
fixed across languages. The language skill supplies the runner, the unit-test
idiom, and the mocking tools.

- **e2e** (`tests/e2e/`): the deployed system, end to end, against a
  production-like system.
- **cli** (`tests/cli/`): the installed command, driven as a user runs it, and
  the harness for those tests. The layer reads the command's output.
- **behavioral** (`tests/behavioral/`): black-box round-trip and scenario
  tests, as a BDD suite. They use the public API as a consumer would. The
  suite holds the public API behaviour, the edge cases, the error handling,
  the refusals, and the per-behaviour tests of a solo class. A solo class
  exposes one public property. A user can read the suite as documentation.
- **integration** (`tests/integration/`): a per-module contract against real
  dependencies. The suite holds the happy path where the parts meet: one test
  method per property, with a sub-case per code path. Stub only true external
  services. A test here may read a private attribute whose value depends on
  an integration.
- **unit**: isolation tests inside the source tree, beside the code they
  isolate. The tests mock the collaborators. Every project has unit tests.

Every suite outside the source tree is a package under the root `tests/`. Two
more suites sit there:

- `property/`: property-based suites. Generated inputs, a model for the
  expected value, and a tunable budget. It runs after the fast suites. Run
  a new or changed property suite at its highest budget before the commit,
  because a low budget misses rare paths.
- `oracle/`: parity suites against a reference: old code, a golden corpus, or
  a model. Temporary during a refactor (`/test-driven-refactor`), or
  permanent.

A rising sub-case count on one property means that the property splits, never
the test. `fuzz/` at a crate root is cargo-fuzz's crash-finding directory, not
a test suite. Never name a property suite `fuzz/`.

---

## N-loop: descend, implement, refactor, ascend

The N-loop generalizes the double loop to one loop per layer. The loop count is
flexible: skip the layers that the change does not touch or that the order's
scope removes.

1. **Add** the new top-level test or tests at the highest appropriate layer
   (the outer red).
2. **Descend**: pick a single failing test. Write the minimal tests one layer
   down that are needed to resolve just that one failure. Recurse downward
   until the required unit tests exist, all failing for the right reason.
3. **Implement** the naive solution to green the unit tests.
4. **Refactor** now that the tests are green. The tests must stay green
   through the refactor. Extract a new class, method, or function in this
   step, not in a new cycle. Fold the refactor into its green commit before
   the next cycle starts.
5. **Ascend** the layers until one more failing test appears. Repeat from
   step 2.

Each layer gets its own red, green, refactor cycle. Inside a cycle, run the
one targeted test, because only its result steers the cycle.

---

## Staged loop (per requirement, naive-first)

Within a descent, drive one requirement at a time, and tighten the constraints
one step at a time:

1. **Behavioral test first, from the consumer's POV.** In `behavioral/`, call
   the public API as a user would. For a CLI-driven change, the test lives in
   `cli/` and runs the installed command. The test is a design tool: get the
   API shape and ergonomics right before you write anything beneath it. Adjust
   it until the call site reads well.
2. **Minimal unit test, naive.** Write the simplest thing that could work:
   in-memory, no infra, no collaborators.
3. **Implement to green.** Write the naive implementation that satisfies
   steps 1 and 2.
4. **Add the next requirement to the unit test** (for example, "must persist
   via the event store"). The new expectation fails and cascades down: it
   drives the new collaborator's first test and its implementation. That
   first test is the collaborator's behavioral test, or its unit test when the
   collaborator has no public API of its own. Recurse from step 1 for that
   collaborator.

Go naive-first, then tighten the constraints through the unit test. Each new
constraint surfaces the next component to build.

---

## Red commits

A simple addition, such as a new attribute with its test, may squash into
one commit, because its red run shows only that the member is missing.
Every bug fix keeps its red commit, and so does every other cycle: the
reproducing test lands red, the fix lands green in the next commit, and the
history demonstrates the failure and proves it resolved. The branch ends
green. A red commit is a step inside the sequence, never the tip at merge. The
header and the body of a red commit follow `/commit-message` (Subject, Body).

A simplification has no unit red: do not write a failing unit test for code
that the change only removes or reduces, because a forced red tests a state
that production cannot reach. The outer red test stays out of the tree until
the slice that greens it lands: run it locally, and quote the red run in your
report.

"Not every commit is green" is not a waiver of verification. A red commit gets
closer inspection than a green one, because the whole claim is that the
expected tests fail in the expected way. At every red commit, report in the
hand-back report and the PR reviewer notes:

1. The failing tests, enumerated, never as a count.
2. The text of each failure, which matches the expectation for that commit.
3. Zero collateral: every pre-existing test still passes, the only failures
   are the ones that the commit deliberately introduces, and lint and
   typecheck report only the errors that the commit introduces, each one
   enumerated.

A one-line error quote is a glance, not verification.

A test that changes after its red run has no red until it runs red again
against the code before the implementation. A failure outside the declared set
that first shows at green belongs to the red commit: fix it there with a
fixup, and repeat the red evidence for the folded commit.

The evidence stays out of the commit body. The stub's error, the clean
collateral, and the passing gates are standard procedure and go unsaid there.

Each test fails on its own line. A runner-level import error is not a red.
With the first red tests, or before them, add the new symbol as a stub that
raises the language's not-implemented error, so that every red test fails
with it. The implement commit replaces the stub bodies. Where the tests
patch collaborators that the stub does not yet bind, each test that fails
individually at setup with the patch-target error is an acceptable red. A
stub declares data at its real value, such as a constant, a field, or a
signature, and leaves only the behaviour unwritten. A placeholder that
equals the value the current code produces lets the new test pass before
any implementation exists. A patch of a collaborator that the consumer does
not bind yet goes on its one test, so that its patch-target error reds that
test alone. Never shape production code to move a mid-branch failure.

A coverage gate counts the uncovered stub, so a stub or red commit can be
coverage-red before its tests arrive. That is expected. State it per commit.

---

## Probes

An assertion written after its code exists has no red, so a probe gives the
evidence: break the exact line that the assertion guards, see that assertion
fail, and restore the line. Run the break, the suite, the restore, and
`git status --short` in one command, because a break left in the tree
survives into the next session, and the suite then runs against mutated
code. Commit a green step before any trial edit on its files. The report
names each probe as a probe, never as a red in the cycle evidence.

---

## Refactor discipline

- Refactor only when green, and only as far as the current cycle's code
  needs: that code, and the older code that must change with it.
- **Tests adapt to the code, never code to tests.** Add dependency injection,
  seams, or factory params only when production has an independent reason for
  them, never solely to ease testing. "I couldn't test it otherwise" is not a
  justification. Prefer mocking the impl detail, or a black-box round-trip.
- Designs that make tests simpler are worth choosing, but need a justification
  beyond testability.

---

## London vs Detroit

The method is a deliberate hybrid of the two schools. The outside-in descent
across layers and the unit layer are London (mockist): mock the collaborators,
and verify the calls. The integration layer and the bottom contract below it
are Detroit (classic, Chicago): use real objects, mock only true external
boundaries, and verify state and return values.
