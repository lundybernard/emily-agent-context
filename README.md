# Agent context export

This repository is a public log of one working Claude Code configuration:
skills, agent definitions, an output style, hooks, a status line, and
settings keys. Each export of that configuration arrives as one new commit.

It is not a package to install whole, and it has no update command. You
read `CHANGELOG.md`, pick the specific changes that you want, and take each
one into your own `~/.claude` by hand.

## Taking a change

`CHANGELOG.md` lists what each export changes, newest first. Each entry
says how to take its changes.

`IMPORT.md` is the tool for the import. Start Claude Code in a clone of
this repository and tell your agent: "Read `IMPORT.md` and walk me through
the import." The agent asks you about each piece, shows you each change,
and copies only what you accept.

## Feedback

Issues and pull requests are both welcome in this repository.

- The owner reviews each pull request.
- A change to these files changes how an agent behaves, so each pull
  request gets a security review before anyone applies it.
- The owner also puts each accepted change into the source configuration,
  so that a later export keeps it.

## Licence

The MIT License in `LICENSE` covers this repository.
`dot-claude/skills/writing-for-agents/` carries its own licence file from
its upstream author.
