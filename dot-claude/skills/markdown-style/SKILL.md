---
name: markdown-style
description: >-
  Gate Markdown with markdownlint-cli2 and apply the rules that the gate trips
  most. Use when you edit a `.md` file or draft a GitHub body.
---

# /markdown-style

This skill holds the gate and the conventions for any `.md` file that this
session edits. It pairs with `/software-engineering`, which owns gate
verification and `EXIT` capture.

## Gate

The gate is the installed `markdownlint-cli2`. Run it only on a tree that
you trust, because it runs code from that tree: its `.cjs` and `.mjs`
configs, and each module that a config names, URL ids included. No flag
turns this off. An external checkout, such as a PR from an unknown
contributor, gets a `Tron` review before the lint, under universal
`## Standing rules`.

```bash
markdownlint-cli2 <files>
EXIT=$?
```

Green is `EXIT=0`. `--fix` repairs the mechanical rules in place. Review the
diff afterward.

A repo that owns a lint task (`pixi run lint`, pre-commit) is the source of
truth for the files that the task reaches. The installed gate covers the
rest.

Use the installed gate. When it is missing, report that to the user and do
not install it. The install runs only on the user's order.

## Rules it trips most

The default rules apply unless the repo carries its own lint config.

- **MD013**: break each line at the end of the thought nearest 80 columns,
  never past them, not after every thought, and not at a fixed column.
  A single token past the limit, such as a bare URL, passes.
- **MD018**: a wrapped line that starts with `#<number>` reads as a
  heading. Rewrap so that a word leads the line.
- **MD029**: a fence or a paragraph inside a numbered step indents three
  spaces under the item, so that the steps stay one list.
- **MD033**: a bare `<placeholder>` renders as an HTML tag and
  disappears. Wrap it in backticks.
- **MD040**: every fence names a language: `bash` for commands, `text` for
  plain output, `yaml`, and `markdown`.

## Mandated shapes

A GitHub body opens with the robot prefix, so it fails MD041 by design.
It wraps as MD013 says, never as one line per paragraph.
Gate it a second time with `--config <name>.markdownlint-cli2.jsonc`,
a scratch file that holds `{"config": {"MD041": false}}`,
and report both exit codes.
A file whose mandated shape repeats sub-headings under different parents
ends with
`<!-- markdownlint-configure-file {"MD024": {"siblings_only": true}} -->`.
