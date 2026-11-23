# Project architecture in Python (BAT template)

The generic file `software-engineering/references/bat-architecture.md` holds
the purpose of BAT and its principles. Read it first. This file gives the
Python layout of the BAT project template
(`lundybernard/project_template`), for apps, services, and libraries:

```text
src/<pkg>/
  __init__.py    # __version__; root GlobalConfig dataclass when config is used
  conf.py        # get_config(...) -> batconf Configuration  (added when needed)
  lib.py         # high-level business-logic functions
  <domain>.py    # classes holding the complex logic that lib.py orchestrates
  tests/         # unit tests (collaborators mocked)
tests/           # behavioral/, integration/, and the other /tdd suites
```

Python specifics:

- **batconf is the config library.** Add the dependency with the batconf
  wiring, not before.
- **`conf.py` / batconf**: `get_config(...)` composes the prioritized
  sources into a `Configuration`. A function that takes its config as a
  parameter is spelled `fn(conf, ...)`. Use the current `NamespaceConfig`
  (`batconf.sources.argparse`), not the deprecated `CliArgsConfig`.
  `GlobalConfig` must use real-class field annotations (no
  `from __future__ import annotations`), because batconf inspects live
  types.
