---
name: python-style
description: >-
  Python conventions: test layout, unittest idioms, the demand-driven object
  (@property), the project-template layout, ruff style, imports, and
  docstrings. Use for a `.py` file or a `pyproject.toml` / `setup.py`
  project.
---

# /python-style

These are the user's Python conventions. **Per-repo `CLAUDE.local.md`
overrides these defaults.** It holds the my-style-vs-project-style contract
(see `/onboard-a-project`).

## References

Read the matching reference before you start the work:

- Writing or editing a test file: `references/unit-test-idioms-py.md`
- New project, restructure, config/batconf work:
  `references/bat-architecture-py.md`
- Any stateful class (demand-driven object):
  `references/object-architecture-py.md`
- A parity proof for an in-place rewrite: `references/parity-proof-py.md`

## Test layout

Prefer `TestCase` from `unittest`. Pytest-style classes are OK: match the
project style.

- `src/<pkg>/tests/`: isolated unit tests, with external deps mocked in
  `setUp`. Run them with the project's test command, or by default with
  `--top-level-directory .`.
- Each root `tests/<suite>/` is a package with an `__init__.py`, run with
  `--top-level-directory tests`.
- A module imports a sibling suite by its absolute path,
  `from tests.<suite>.<module> import <name>`.
- `tests/property/__init__.py` registers the Hypothesis profiles, so every
  runner loads them before any test module.
- A coverage floor sets `precision = 2` beside `fail_under`, because
  coverage compares the total rounded to the report precision: at the
  default precision of 0, a floor of N passes a total down to N − 0.5.

## Code style

Ruff formats and lints (`pyproject.toml`). Use single quotes. Set
`line-length = 79` for ruff: `/software-engineering` (Line length) holds the
rule.

Annotate types always. Prefer `Protocol` over ABCs.

Before Python 3.14, an annotation that names a class defined lower in the
module raises `NameError` at import. A top-down reorder therefore quotes
such annotations (`list['<Class>']`) and passes the gate on the oldest
supported interpreter. A batconf config dataclass keeps real-class
annotations, so define its field classes above it.

### Naming

In Python, the keyword exclusion of `/software-engineering` (Naming) covers
a name whose lowercase form is a soft keyword (`match`, `case`, `type`),
because the property or local name that derives from it reads as the
keyword.

### Public surface

In Python, the private name of `/software-engineering` (Public surface) is
`_<name>`, for a stored attribute and a property alike. A raw input that
readers use only in a derived form is stored as `_raw_<name>`. Dataclass
and `NamedTuple` fields keep public names, because a field name is also the
keyword of the generated constructor.

### Comprehension formatting

Format comprehensions by hand. A comprehension or generator with more than
one clause, a second `for` or an `if`, puts one clause per line. Each `if`
indents one level under its `for`, and an `and` continuation aligns with its
`if`. The reader then sees each loop and which loop each filter narrows. A
trailing `# fmt: skip` on the statement holds the layout against ruff, at no
cost in lines. Use `# fmt: off` / `# fmt: on` only when `# fmt: skip` cannot
hold the layout.

```python
matrix = [
    (key, value)
    for key in keys
        if key.startswith('a')
    for value in values
        if value >= 0
]  # fmt: skip
```

The `# fmt: skip` goes on the closing line of the whole statement, also when
the generator is a call argument.

## Version-dependent code

`/software-engineering` (Version-dependent code) holds the rule. In Python,
the selector tries `from <module> import <name>` and falls back on
`except ImportError:`. A stdlib conditional import, such as `tomllib`,
carries `# type: ignore`, and on the same line `# noqa` goes before
`# type: ignore`. A test forces the fallback with
`patch.dict('sys.modules', {'<module>': None})` and the primary branch with
a stand-in module. A consumer patches the selector with `autospec=True` and
asserts on its return value. The exclusions to leave out are
`# pragma: no cover`, the version skip decorators, and a module-level
`if sys.version_info` block.

## Imports

Import specific symbols, not whole modules, so that `patch` targets stay
unambiguous.

The exception is `sys.stderr`: keep `import sys`, and use
`sys.stderr.write(...)`. Never write `from sys import stderr`, because a
test that replaces `sys.stderr` at call time does not reach a directly
imported name.

Inside a package, a module imports a sibling module by a relative path:
`from .<module> import <name>`. A test and a script outside the package
import by the absolute name, because a `patch` target names a module by its
absolute name and a script has no package. A module that runs as a script
(`if __name__ == '__main__':`) is the exception: a relative import fails there.

## Docstrings

A public member follows the SciPy/NumPy conventions (`Parameters`,
`Returns`, `Raises` with underline headers). A private member or a test
takes a short summary. For a `cached_property` descriptor, a one-liner and
`Raises` are sufficient.
