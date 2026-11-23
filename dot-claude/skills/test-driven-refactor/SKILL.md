---
name: test-driven-refactor
description: >-
  Change the structure of code that already works, from pin to retire, under
  an oracle suite. Use before the first commit of a refactor PR: legacy code,
  a rewrite, a conversion, or a module replacement.
---

# /test-driven-refactor

This skill is the process of a refactor PR (`/pr-crafting`, "Kind of PR"): a
sweeping change to the structure of existing code, such as legacy code, a
rewrite, or a module replacement, with no new feature and no major behavior
change. It replaces and extends the `/tdd` cycle, which serves new code and
incremental development. It pairs with `/tdd` (N-loop, red commits, refactor
discipline) and with the language skill (runner, layout, suite paths), and it
owns the **oracle** bracket around the conversion ("Oracle suites").

---

## Oracle suites

A conversion or rewrite earns an oracle (characterization) suite. The oracle
pins current behavior, referees parity while the new code lands, and dies with
the old code, except a test that adds coverage that the durable suites lack
(step 7 of the bracket). It is not one of the durable test layers. It lives in
`tests/oracle/`, apart from every durable layer, per the `/tdd` Suite layout.
An oracle against a durable reference, such as a golden corpus or a model, may
stay in that package after the refactor.

Pin the oracle at a boundary that survives the cutover, such as a public entry
point or a CLI command, so that the same pin runs before and after the cutover
commit. Before the pin lands, count the code paths that its inputs reach, and
widen the inputs in a leading `test:` commit where a path stays unreached.

The oracle characterizes what the code does, not what it should do. By
default, a bug that the work finds stays pinned, and its fix is a follow-up PR
after the refactor merges; a bug that blocks the refactor gets a bugfix PR
that merges first, and the refactor then continues. Each bug is also a signal
that can change the course of the work, so judge it case by case: how serious
is it, does it block the refactor, and does the architecture need a rethink?
Stop early only when a bug blocks the work or forces a redesign, and list
every bug with its decision in the hand-back report and the PR reviewer
notes: a refactor promises no behavior change, so the reviewer must see each
bug that it keeps.

Scaffolding follows the current test style. A short lifespan is not a style
exemption. Reviewers read scaffolding commits as closely as durable ones, and
a retired shape in new code reads as an error, whatever its lifespan. State
the oracle's purpose in the PR reviewer notes, not only in the module
docstring.

When you rewrite a module in place and no oracle suite exists, compare the
old module from the base commit and the new code on generated inputs: same
answers, same errors. Then plant one mutant in the new code as a probe
(`/tdd`, Probes), and show that the comparison fails on it, because a
comparison that cannot fail proves nothing. For Python, use the recipe in
`python-style/references/parity-proof-py.md`.

---

## The bracket, step by step

Each step is a commit or a small commit group, and the branch reads as the
proof. `/tdd` owns the red-commit evidence, the stub conventions, and the
coverage-red handling.

1. **Pin.** Write the oracle against the current code, and commit it green.
2. **Declare.** Add the new surface as a stub that raises the language's
   not-implemented error.
3. **Red.** Descend outside-in per `/tdd`: the consumer contract first, then
   the unit layer, each red for the right reason.
4. **Green.** Implement the new code.
5. **Prove parity.** Extend the oracle to check that the new surface answers
   as the old one does: same inputs, same answers, same errors.
6. **Cut over.** Route every consumer through the new surface.
7. **Retire.** Remove the superseded code. An oracle test that adds no
   coverage dies with it: the durable layers keep the new surface covered.
   An oracle test that adds coverage that the durable suites lack joins
   them. The usual case is a new test that fuzzes: keep it as a property
   test (`/tdd`, Suite layout), delete only its comparisons against the old
   code, and assert on the actual output in their place. Where the durable
   suites already hold tests that fuzz that code, update those and drop the
   oracle test.

Preparatory mechanical changes, such as renames and moves, ride at the front of
the branch, before the pin, so that the whole history reads in the final
vocabulary. `/pr-crafting` owns the branch ordering and the history rewrites.
