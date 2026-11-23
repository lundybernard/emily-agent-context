# Unit test idioms

These idioms hold in every language. The idioms file of the language skill
adds the spelling for its test framework. The Rust file is
`unit-test-idioms-rs.md` in this directory.

Contents: isolation, assertions, test doubles, fixtures, test names and
sub-cases, and the three-phase test shape.

## Isolation

A unit test imports only the module under test and the standard library.
It reaches each collaborator, and each type that a collaborator defines,
through the module under test, and it substitutes each collaborator there.
A direct import of another source module belongs in an integration test.

A unit test performs no real filesystem I/O. Substitute every read and
write at the boundary of the module under test. Temporary directories and
committed fixture files belong to the suites under the root `tests/`.

## Assertions

`/software-engineering` (Demand-driven objects and isolated tests) names
what a unit test asserts. A unit test never asserts a collaborator's
rendering: no serialized or parsed document text, no full-document
equality, and no golden copy of a collaborator's output. The assertion
decides the layer, so mocked collaborators do not make such a test a unit
test.

An expected message or name is a literal in the test, not the module's own
constant, because a constant compared with itself cannot show a wording
defect.

Lead with the positive assertion, the returned value or the raised error.
A non-call assertion only names a branch that the unit skips, and a
positive form replaces it where one exists: a call count after two reads
states a cache, and an equality on the recorded calls states an order. A
bare non-call still passes once the read moves to another path.

Non-call assertions that repeat across sibling tests mark one sequence that
their callers share. Sink the sequence into one method on the object that
owns the data, and pin it there once.

## Test doubles

Spec every test double from the expected input type, or constrain it to
exactly the attributes that the code under test reads. Every double does a
job: the test asserts its calls, the double blocks a side effect, or it
carries the attributes that the code under test reads. A double that does
none of these becomes a real value, and a standard-library value or pure
function is fine in a unit test.

## Fixtures

A shared fixture is a module-level function that each test class calls
from its own setup, and a shared helper is a plain function that takes the
fixture as an argument. Never write a base test class that carries setup or
helper methods, so that the class that a reader opens shows its own
fixture.

A fixture value names its role in the test, such as `<role>.md`, never a
realistic value that explains nothing. Echo the sub-case or scenario name,
and keep any format that the code requires.

## Test names and sub-cases

Write one test class per subject. A test class or a test that grows too
large means that its subject does too much, so split the subject, never the
test.

One test covers one class member and takes its name, and every code path
of that member is a sub-case inside it, never a second test. Name a test
after the thing that it tests, not after the assertion.

A module-level function takes its own test class, with one test per
behaviour. Group functions into one class only when three or more fire
together, share an identical setup, and take a clear domain name, and then
give each grouped function exactly one test, with a sub-case per code path.
Never name a test after a function and a behaviour together, because that
name blurs which function is under test.

A solo class, which exposes one public property, also takes one test per
behaviour, in the behavioral suite.

## Three-phase test shape

A test runs in three phases. It sets up the case. It calls the code under
test and binds the result to a name. It asserts on that name and on the
collaborators' calls. The shape holds in every language, and the template
uses Python syntax:

```python
def test_<unit>():  # four or more statements
    <set up the case>

    <result> = <call the code under test>

    <assert on <result> and on the collaborators' calls>


def test_<unit>():  # two statements
    <result> = <call the code under test>
    <assert on <result>>
```

Blank lines sit only at the phase boundaries, never inside a phase: an
assertion, a comment, and the next assertion stay contiguous. Count
statements (logical lines), not physical lines: an expression wrapped over
several lines is one statement. Two statements are never separated. Three
are separated when any one of them wraps past one physical line. Four or
more are always separated.

A case that needs more than one execute-assert cycle keeps each
two-statement cycle contiguous and puts a blank line between cycles. It also
carries a comment that says why the case needs more than one cycle. A
sub-case block inside a test repeats the same three phases.

Bind the call under test to a name, and never nest it inside an assertion.
A nested call shares a stack frame with the comparison, so the failure reads
as an assertion error instead of pointing at the call. Such a line also
cannot be read aloud. The rule has no exception for a cheap call. A second
call result of another type takes its own name, never the first name again.
