# Demand-driven object in Python

The generic file `software-engineering/references/object-architecture.md`
holds the definition of a demand-driven object, its methods, and the known
names of its parts. Read it first. This file gives the Python spelling. In
Python, `__init__` stores the raw inputs, every derived value is a
`@property`, and `@cached_property` is the optimization for a value that
cannot change during the object's life. An action is a plain method.

```python
class ThingLoader:
    def __init__(self, raw: str) -> None:
        self._raw = raw             # stores the input, unmodified

    @property
    def result(self) -> str: ...            # extracts from _resource

    @cached_property
    def _resource(self) -> <Resource>: ...  # I/O; costly, never updated

    @property
    def _parsed(self) -> str | None: ...    # validates; returns value or None
```

The empty value of a validating property is `None`. Write
`if self._parsed:`, not `if self._is_valid:`.

A test sets only what is settable, an attribute or a `@cached_property`. A
`@cached_property` stores its value in `__dict__`, so assignment bypasses
the computation:

```python
def test_result(t) -> None:
    t.tl._resource = Mock(spec=['value'], value='expected')
    result = t.tl.result
    t.assertEqual(result, 'expected')
```

A test that clears a cached value writes
`t.<subject>.__dict__.pop('<name>', None)`. The `None` default prevents a
`KeyError` when nothing is cached yet, so a red test fails on the stub.

A plain `@property` has no setter, and assignment raises `AttributeError`. A
unit test lets a simple or cosmetic intermediate property compute from the
settable state. Where that makes the test hard to read, substitute the
property on the class:

```python
@patch.object(ThingLoader, '_parsed', new_callable=PropertyMock)
def test_resource(t, parsed: PropertyMock) -> None:
    parsed.return_value = 'a-valid-value'
    resource = t.tl._resource
    t.assertEqual(resource.source, 'a-valid-value')
```
