---
name: software-engineering
description: >-
  Sets the working style for code projects: naming, definition order, public
  surface, named intermediates, demand-driven objects and isolated tests,
  and gate verification. Use when you write, debug, or edit code in any
  software project.
---

# /software-engineering

## Core principles

- **Simplicity first**: make every change as simple as the problem allows,
  with minimal code impact.
- **YAGNI**: build what the requirement demands, and nothing speculative.
- **Upstream first**: when a third-party or vendored dependency lacks a
  feature, send the fix upstream, use the dependency's own options and
  hooks, or work around the gap in your own code. The dependency's source
  stays unpatched, because a local patch forks behaviour out of sight and
  breaks on the next update.
- **Composition over inheritance.**

---

## Working style

Work red, green, refactor, in that order (`/tdd`). The refactor step serves
the cycle's code ("Refactor discipline"). Before the first edit of a task,
name the kind of PR, which sets the process: `/pr-crafting`, "Kind of PR".

When you find an adjacent problem outside the files under change, name it in
your report: a defect outside the task as a later task, a prerequisite, or a
sign to rethink the approach, and a refactor of existing code that the
change does not need as an issue for a targeted refactor PR. Do not fix it
and do not pass it in silence: the change keeps its scope, and the finding
reaches the user. When it blocks the task, stop and say so.

Clarify before a non-trivial design decision (architecture, responsibility
splits, API shape, rename vs. edit-references). On a well-scoped task, act
first.

---

## Naming

Class and type names are nouns in the project's own vocabulary. Read its
existing classes, schema docs, and CLI nouns first. The action becomes a
method, and the result becomes a value: `<Entity>.<verb>()` sets
`<entity>.<past-participle>`. A `<Verb>ing` class never names the operation.

What the object holds decides the noun. A result or an entity takes its
entity noun, never a word that reads as both noun and verb (`Match` for a
search result). A class that represents one change to stored data takes the
noun of that change, such as `Addition` or `Completion`. The class holds the
inputs of the change and derives the outputs, and a method such as `write()`
can write the outputs. A class that only wraps one operation does not take a
change noun.

Exclude two readings of an entity name. `New<Entity>` reads as a factory.
`<Past-participle><Entity>` and `<State><Entity>` read as a state of that
entity. A qualifier that names the kind of entity (`<Format>View`,
`<Entity>Node`) stays allowed. Classes are nouns, and an ambiguous name costs
a parse on every read. The keyword-collision exclusions differ per language,
and the language skill lists them.

```text
<Entity>.<verb>()                      # the action: a method
<entity>.<past-participle>             # its result: a value
[<Entity>]<Change>(<inputs>).<output>  # one change: inputs in, outputs out
New<Entity>                            # excluded: reads as a factory
<Past-participle><Entity>              # excluded: reads as an <Entity> state
<State><Entity>                        # excluded: reads as an <Entity> state
```

---

## Definition order

The highest-level definition comes first, in a module and in a class. The
definitions that it references follow it, in first-reference order, and the
walk skips any definition already placed. The walk repeats down the file. A
reader meets each concept before its parts.

```text
entry     # references part_a, then part_b
part_a    # references part_c
part_b
part_c
```

In a language that resolves names at call time, this order is always legal. A
module-level or class-body expression evaluates at import and forces its
inputs above it. Make that value a property on an object instead. Functions
are verbs. Objects and properties are nouns.

In a class, data leads: the class constants and the constructor. The members
follow in walk order from the first public member. A helper becomes a method or
module function after its first caller. Nest a helper only when encapsulation
demands it.

New code follows this order from the first line. A file already written
bottom-up keeps its order while other work passes through it, and a new member
joins it in walk order. The agent names such a file in its report and proposes
the reorder. The reorder lands as its own mechanical commit, because a reorder
inside a behavioural change hides that change from the reviewer.

---

## Public surface

A class exposes only what a consumer reads, and a module exposes only what
another module reads. An attribute, stored or computed, is private unless
another production object reads it. Another instance of
the same class is another object, so a read across instances, such as a
parent that reads its children, makes the name public. A test read never
makes a name public. The language skill gives the private spelling.

**Why:** each public name is a contract that every change must keep. When
only production readers widen the surface, it stays as small as the code that
depends on it, and each step behind it stays free to change, split, or move.
If test reads counted, the surface would grow with test coverage instead.

**How to apply:** before you name the members of a class, read the production
code that consumes it, and list the names it reads. Those names are the public
interface. Each takes the plain noun for the finished value that the consumer
wants: `<entity>.<value>`, never the name of a step that computes it. Every
other attribute is private: the raw input and each intermediate step. The
consumer owns the interface, which is the dependency inversion principle, so
the class speaks in the consumer's terms, not in the order of its own
computation. When another production object starts to read a private name,
the name goes public in that change.

---

## Named intermediates

Inside a class, a value that is computed from the object's state and then
used is a property of its own: a sibling of the member that reads it. Public
surface decides whether the sibling is private. A local name holds only a
loop or comprehension variable, a value derived from one, or a value that
depends on a method argument. The code reads the object's attribute at each
use. Each step is then auditable and testable alone. A test sets the state
and reads the step, so it needs fewer mocks and does not need a call
assertion on an intermediate. A traceback names the step, and a debugger
reads it.

The degree of the split is a judgement call. Split when the split simplifies
the calling code and its tests.

A one-line statement holds at most two nested calls, and an expression
holds at most three levels of brackets of any kind, call parentheses
included. Past either cap, the inner value becomes a sibling property, or a
local name in the cases that the first paragraph keeps. Each line then
reads as one named step, and a traceback line points at one step.

A module-level function tells a simple story. Its body says what happens to
the objects that it operates on, and the computation lives in their methods.
In the refactor step, a function that needs a computed intermediate marks a
missing class or method. That work moves behind a method on the domain
object, which uses the helper classes internally. A function that builds a
helper object and drives it becomes `<Entity>.<verb>(<args>)`, and the
helper stays internal.

Before you lay out a new project, restructure one, or add configuration,
read `software-engineering/references/bat-architecture.md`. It holds the
project architecture: the thin API module of functions, the domain classes
that hold the complex logic, and optional config. Functions are part of the
public API where they fit, and a domain class may be written for the public
API, or promoted to it, when it provides the best interface. The
architecture file of the language skill adds the layout.

---

## Demand-driven objects and isolated tests

A stateful class is a demand-driven object. Its constructor stores the raw
inputs and computes nothing. Each derived value computes on read from the
current state, so every read and every method acts on the state as it is.
Cache a derived value only when nothing that it reads can change during the
object's life, because a cached value that reads live state goes stale
without an error. Before you write or review a stateful class, read
`software-engineering/references/object-architecture.md`. It holds the full
definition: the chain of properties, the validating property, methods, and
the known names of the parts. The object-architecture file of the language
skill adds the spelling. No Rust skill exists, so the Rust file is
`software-engineering/references/object-architecture-rs.md`.

A unit test is an isolated, London-style test. It loads only the unit under
test and mocks every collaborator. It assigns its starting state and never
calls the code under test to reach that state. It asserts only what the unit
computes: a return value, a call that it makes, or a payload that it builds.
A failure then names one unit. A test whose expected value another module
produces belongs to the integration suite. The language skill gives the
spelling of each rule.

Before you write or review a test in any language, read
`software-engineering/references/unit-test-idioms.md`. It holds isolation,
assertions, test doubles, fixtures, test names and sub-cases, and the
three-phase test shape. The idioms file of the language skill adds the
language specifics. The Rust file is
`software-engineering/references/unit-test-idioms-rs.md`.

---

## Line length

A code line holds at most 79 characters, in every language, so that it fits
an 80-column display with one column free. The formatter enforces the limit,
and a repo's own configured limit overrides this one. The language skill
names the formatter setting, and
`software-engineering/references/object-architecture-rs.md` names it for
Rust.

---

## Version-dependent code

Code that differs by runtime version puts the choice in a selector
function, which returns the version-specific callable or value at call
time, and a comment on the fallback branch names the end-of-life date that
removes it. Unit tests force each branch of the selector on every version
in the matrix, and each consumer substitutes the selector itself. Leave out
coverage exclusions and version skips, because each one hides a branch, and
the branch then rots unseen until its version arrives.

Done when the coverage report shows every branch covered on the oldest and
the newest version in the matrix.

---

## Gate verification

Run a test or lint gate unpiped, or redirected to a file, and capture `EXIT=$?`
on the line after the command. Green means exit code zero, not a success
string that a grep or a tail found. A chained gate (`<lint> && <format-check>`)
prints the first tool's success while the second tool fails. A pipe replaces
the command's exit code with the exit code of the filter. Quote the summary
lines from the saved file.

Read each exit code before the next step, and commit in a later call than
the gates: an `echo EXIT=$?` in the same call exits 0 and lets the commit
land on a red gate. When a gate is red at the base, and the project does not
run it or the user says to continue before the base fix merges
(`/pr-crafting`, stage 1), run it at the base and at the tip, strip the line
numbers, and diff the two logs: an empty diff shows that the change adds no
finding. The diff does not cover our lint on a file that the branch edits,
because that file gets its lint pass first (`/pr-crafting`, "Baseline"),
and its gate is a clean result.

---

## Git

To author, amend, or rebase a commit, load the `/git-workflow` skill.
