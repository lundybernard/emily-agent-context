# Object architecture

These rules hold in every language. The object-architecture file of a
language adds the spelling. Two language files exist. The Python file is
`python-style/references/object-architecture-py.md`. The Rust file is
`object-architecture-rs.md` in this directory, because no Rust skill exists.

Contents: the demand-driven object, methods, the known names for the parts,
tests, and the template.

## Demand-driven object

A **demand-driven object** stores its raw inputs in the constructor and
computes nothing there. It derives every other property on read from the
current state. A multi-step job, such as load, parse, validate, and build,
is a chain of properties: each property is one step, and it reads the step
before it. Each intermediate value is its own named property, and no local
variable or parameter threads an intermediate through the steps. A
validating property returns the valid value or an empty value, never a
boolean. The object changes state only through methods.

A **property** (Meyer's "query") is a named value that the object gives on
read. The caller does not know whether the object stores the value or
computes it. That rule is Meyer's Uniform Access Principle: "All services
offered by a module should be available through a uniform notation, which
does not betray whether they are implemented through storage or through
computation." A read of a property changes nothing. That rule is Meyer's
Command-Query Separation: "Asking a question should not change the answer."
A **method** (Meyer's "command") is an action. The language file gives the
spelling of both.

The object caches a property only when nothing that the property reads can
change during the object's life. The cache rule is the same in every
language and has no exception. A property that reads live state derives on
every read.

The reasons:

- A read of the result pulls each step that it needs, and each step derives
  from the state as it is at that moment.
- Each step has a name, so a reader audits it alone and a test reads or
  substitutes it alone. This holds for a cheap step too: a joined path or a
  split string is its own property, not a line in the constructor.
- A cached value that reads live state goes stale without an error.
- A validating property names a value, not a question. The caller tests the
  value and then uses it, and no second member holds the answer apart from
  the value.

## Methods

The object may carry methods. Two examples are an adapter for a web API with
a post operation, and an adapter for a saved file with a load operation and
a save operation.

- A method reads the properties that it needs when it runs, so it acts on
  the state as it is.
- After a method, the next read derives from the new state.
- A method that replaces a stored input is the reason for the cache rule: a
  cached value that read the earlier input does not change with it.
- No method clears a cache. A property that reads an input that a method
  replaces derives on every read.

## Known names for the parts

No accepted name covers the whole pattern, so these files use "demand-driven
object". Each part has an accepted name, and a reader can look it up:

| Part             | Known name                               | Source      |
| ---------------- | ---------------------------------------- | ----------- |
| Constructor      | Constructor does Real Work (the flaw)    | Hevery      |
| Derived value    | Replace Derived Variable with Query      | Fowler 2018 |
| Intermediate     | Replace Temp with Query                  | Fowler 1999 |
| Property read    | Uniform Access Principle                 | Meyer       |
| Property, method | Command-Query Separation: query, command | Meyer       |
| Cached property  | Lazy Initialization                      | Beck        |
| Cached property  | Memoization                              | general     |
| Whole chain      | Queries: demand-driven compilation       | rustc guide |

The sources: Hevery, "Guide to Writing Testable Code", 2008. Fowler,
"Refactoring", 1999 and 2018. Meyer, "Object-Oriented Software
Construction", second edition, 1997, for both principles and, on page 57,
for the sentence of the Uniform Access Principle. Meyer, "Eiffel: a language
for software engineering", slides, 2012, for the sentence of Command-Query
Separation. Beck, "Smalltalk Best Practice Patterns", 1997. The Rust
Compiler Development Guide, chapter "Queries: demand-driven compilation".

## Tests

A unit test assigns the starting state and reads one property. It does not
call the earlier steps to reach that state, so each step is testable alone.
The test assigns a stored input or a cached value. Where the language allows
it, the test can also substitute a property with the means of its test
framework. `unit-test-idioms.md` in this directory holds the shape of the
test, and the language file gives the spelling.

When a step moves out of a member into a property of its own, the cases
that drive the step's logic move into the test of the new property, and
the consumer's test keeps only its own step.

## Template

The template uses Python syntax. `__init__` is the constructor, and `self`
is the object. `@property` marks a computed property, which a caller reads
as `<entity>.<result>`. `@cached_property` marks a property that stores its
value after the first read.

```python
class <Entity>:
    def __init__(self, <raw_input>):
        self.<raw_input> = <raw_input>    # stores the input, computes nothing

    def <verb>(self, <argument>):         # a method: reads when it runs
        <act on self.<result> with <argument>>

    @property                             # a property: derives on every read
    def <result>(self):
        return <build from self.<validated>>

    @property                             # a validating property
    def <validated>(self):
        return <self.<parsed> when it is valid, else the empty value>

    @cached_property                      # a cached property: <raw_input> is
    def <parsed>(self):                   # fixed for the object's life
        return <parse self.<raw_input>>
```

Members read top-down, per Definition order in `/software-engineering`: the
constructor, then the highest-level member, then each property that it
reads. Public surface in `/software-engineering` decides which members are
private.
