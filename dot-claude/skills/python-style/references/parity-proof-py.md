# Parity proof in Python

`/test-driven-refactor` (Oracle suites) holds the rule and the mutant step.
For an in-place rewrite, the Python recipe loads the old module from the
base commit beside the new one, and compares the two under Hypothesis:

```python
import subprocess
import sys
import types
import unittest

from hypothesis import given, strategies as st

from <pkg> import <module> as new


def base_module(ref: str, path: str, package: str) -> types.ModuleType:
    source = subprocess.run(
        ['git', 'show', f'{ref}:{path}'],
        check=True, capture_output=True, text=True,
    ).stdout
    old = types.ModuleType(f'{package}.<module>_base')
    old.__package__ = package
    sys.modules[old.__name__] = old
    exec(compile(source, f'{ref}:{path}', 'exec'), old.__dict__)
    return old


old = base_module('<base>', 'src/<pkg>/<module>.py', '<pkg>')


def outcome(fn, *args):
    try:
        return fn(*args)
    except Exception as error:
        return type(error), str(error)


class ParityTests(unittest.TestCase):
    @given(<strategy>)
    def test_<fn>(t, <input>):
        expected = outcome(old.<fn>, <input>)

        ret = outcome(new.<fn>, <input>)

        t.assertEqual(ret, expected)
```

`__package__` lets the old source resolve its relative imports, and the
`sys.modules` entry lets a dataclass in it resolve its annotations. `outcome`
makes a raised error part of the answer. Compare plain values, because an
instance of a class that the old module defines never equals an instance of
the new class.
