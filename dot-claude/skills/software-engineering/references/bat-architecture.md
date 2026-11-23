# Project architecture (BAT)

BAT is the project architecture of these skills, for apps, services, and
libraries. BAT stands for "Basic Automation Tools". It gives DevOps
engineers, automation engineers, and IT staff a framework for the tools
that they need. The framework is better than a loose pile of scripts, and
it does not lock a project in as a heavy framework does. It holds best
practices and hard-learned lessons. The config library grew out of BAT's
need for configuration management.

These rules hold in every language. The architecture file of a language
skill adds the directory layout and the config library. One language file
exists, for Python: `python-style/references/bat-architecture-py.md`.

## Modules by role

```text
<API module>       # high-level business-logic functions
<domain modules>   # classes that hold the complex logic
<config module>    # composes the configuration; added when it is needed
```

`/tdd` (Suite layout) places the tests.

## Principles

- **The API module is thin and readable.** It holds high-level functions
  (`add_<x>`, `get_<x>`) that a junior developer and a non-technical reader
  can follow. The complex logic lives in domain classes that the functions
  call, so each function body stays high-level and obvious.
- **Functions are part of the public API where they fit.** A domain class
  may also be written for the public API, or promoted to it, when it
  provides the best interface. The public API serves every consumer: a
  library import, a script, the CLI, a TUI, a GUI, and a web-API endpoint.
- **Config is an optional convenience, never a requirement.** Each function
  works alone with sensible defaults. Add the config module and its
  dependency when a function needs config, not before.
- **The developer chooses how a function gets its config.** These rules do
  not prescribe one way. A function that takes the config as a parameter
  (`<fn>(<conf>, ...)`) keeps its inputs visible. A global configuration is
  also possible: the config library has some support for it, and the
  documentation of the library warns about its risks.
- **One function composes the config from a prioritized list of sources.**
  By default, command-line arguments override environment variables, which
  override the config file, which overrides the coded defaults.
