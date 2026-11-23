# unittest.TestCase idioms

The generic file `software-engineering/references/unit-test-idioms.md`
holds the rules, under the same headings as this file. Read it first. This
file gives the Python spelling.

Contents: isolation, assertions, test doubles, fixtures, test names and
sub-cases, and the three-phase test shape.

Use `t` instead of `self`:

```python
def setUp(t) -> None:  # pylint: disable=arguments-renamed
def test_something(t) -> None:
```

## Isolation

A unit test imports the module under test as `from <pkg> import <module>`
or `from <pkg>.<module> import <fn>`.

When a type checker flags the import of a name that the module under test
binds but does not export, keep the import and put the checker's suppression
comment on that test line:
`from <package>.<module> import <Name>  # type: ignore[<error-code>]`. The
module under test re-exports a name only when the name belongs to its
public API.

## Assertions

The positive assertion is the returned value or `assertRaises`, and the
non-call assertion is `assert_not_called`. The positive forms that replace
a non-call are `assert_called_once_with` after two reads, for a cache, and
an equality on `mock_calls`, for an order. Pin a sunk sequence with
`mock_calls`.

## Test doubles

Patch external deps in `setUp` with `addCleanup`, so that every test starts
clean:

```python
SRC = '<package>.<module>'


class <Subject>Tests(TestCase):
    """Unit tests for <package>.<module>.<symbol>."""

    <dep_one>: MagicMock
    <dep_two>: MagicMock

    def setUp(t) -> None:
        for target in ('<dep_one>', '<dep_two>'):
            patcher = patch(f'{SRC}.{target}', autospec=True)
            setattr(t, target, patcher.start())
            t.addCleanup(patcher.stop)
```

A type checker cannot follow `setattr`, so each name that the loop binds
takes a class-level annotation.

A patch that one test needs is a `@patch` decorator on that test, never a
`with patch(...)` block nested in its body. The body then keeps its three
phases at one indent level, and the test's substitutions read from its header.

Spec a mock as `Mock(spec=<Type>)` or `Mock(spec=['<attr>', '<attr>'])`,
never as a bare `Mock()`. Pass `autospec=True` to every `patch` that puts a
mock in place of an attribute that exists, except a property.
A mock that does no job becomes a real value or a `sentinel`,
and a stdlib type such as `Path` or `date` is fine.

Under `autospec`, the mock of a `cached_property` member takes
`MagicMock(spec=['<attr>', '<attr>'])`, with the attributes that the code
reads.

`patch('<module>.<Class>', autospec=True)` specs the class and its methods,
but `<Class>.<factory>.return_value` stays unspecced. Build
`Mock(spec=<module>.<Class>)` and set it as the `return_value` of the
factory. Reach the class through the module under test, which keeps import
isolation, and build the spec before the patch starts.

## Fixtures

A shared fixture function runs from the `setUp` of each class. The runner
discovers a base `TestCase` as a test that runs nothing.

Create the subject in `setUp`, named as Python names an instance:
`t.task = Task()`, `t.some_task = SomeTask()`. Class initials
(`t.st = SomeTask()`) are allowed for brevity or where the full name breaks
the formatting. Never use a single letter. Reuse it across subtests. Set
the needed state at the start of each subTest, and create no fresh inline
instances.

Annotate defaulted params with comments:

```python
t.my_class = MyClass(
    input='valid',
    # Default: mode='strict',
    # Default: retries=3,
)
```

## Test names and sub-cases

**Name TestCase classes `<Subject>Tests`, never `Test<Subject>`.** Write
`TaskSnapshotTests`, not `TestTaskSnapshot`. The subject leads, and the suffix
marks the role.

**Every TestCase opens with a docstring naming its target**:
`"""<Kind> tests for <package>.<module>.<symbol>."""`. The docstring and the
call sites make the exact symbol greppable, and the class name stays
CamelCase.

A module-level function takes its own `<FnName>Tests` class, with one
method `test_<behaviour>` per behaviour. Each function of a group takes one
`test_<fn>`, with a `subTest` per code path.

A test name is `test_` plus the full member name, with every underscore
kept: `_<name>` gives `test__<name>`, and `__<name>__` gives
`test___<name>__`.

A member test with a defaulted parameter, public or private alike, opens
with `with t.subTest('default parameters'):`, which asserts that each
defaulted parameter has its intended effect: the value that it sets or the
state that it results in. Every member test takes one sub-case per code
path, named for that path or its behaviour, such as
`'returns None when <condition>'` or `'raises <Error> when <condition>'`.
A move of the member between public and private leaves its test as it is.
Loop over an input matrix only where a code path needs it: wide input
coverage belongs to a property suite (`/tdd`, "Suite layout"). Call
`mock.reset_mock()` at the top of each later subTest that reuses a mock.

## Three-phase test shape

The bound name is `ret`, as in `ret = <call the code under test>`. The
sub-case block is a `subTest` block. A wrapped expression is a bracketed
one. The assertion is an assertion method, so the rule bans an expression
like `t.assertEqual(<Cls>(<raw>).<method>(0, <x>), <expected>)`. Reading a
caught exception's message,
`t.assertEqual(str(caught.exception), <text>)`, is assertion mechanics: the
code under test already ran on its own line inside the `assertRaises` block.
A `with t.assertRaises(...)` block is the execute phase, and its header and
the call inside count as two statements.
