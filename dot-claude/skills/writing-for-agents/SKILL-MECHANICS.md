# Skill mechanics

This file is the skill-specific branch of [`writing-for-agents`](SKILL.md).

## Invocation

In Claude Code, three frontmatter settings trade the two loads:

| Frontmatter | Name in this file | Who invokes | Description in context |
| --- | --- | --- | --- |
| (default) | model-invoked | Agent and human | Yes |
| `disable-model-invocation: true` | user-invoked | Human only | No |
| `user-invocable: false` | agent-only | Agent only | Yes |

A model-invoked skill pays permanent context load for discovery, and other
skills can reach it. Pick it only when the agent or another skill must reach
the skill on its own. Its description carries the trigger branches, and the
pointer rules in `SKILL.md` apply in full. A model-invoked skill whose content
is all reference is also one home for shared reference, because every other
skill can reach it.

A user-invoked skill pays no context load, but it spends cognitive load: the
human must remember that the skill exists. Its description serves only the `/`
menu, so a one-line summary does the job. An agent-only skill suits background
reference that is not a command for the human to type.

Two more levers narrow a skill's reach. `paths:` limits automatic loading to
work on matching files. Its patterns are relative to the current working
directory, and files outside that directory never match. `skillOverrides` with
`"name-only"` lists the skill without its description. That frees room in the
skill listing, which has a character budget and drops the descriptions of the
least-used skills first.

Shared reference that two user-invoked skills both need cannot live in either
skill, because neither skill can fire the other. Push it to a plain file
outside the skill system, as external reference that any skill can point at.

## Frontmatter

A skill that runs outside Claude Code keeps to the six Agent Skills fields:
`name`, `description`, `license`, `compatibility`, `metadata`, and
`allowed-tools`. A claude.ai upload or the Skills API rejects any other key.
Claude Code ignores a misspelled field without an error, so check each field
name against the frontmatter table in the Claude Code skills docs. The
description says what the skill does and then when to use it, with the key use
case first, because Claude Code cuts a long description in the skill listing
(see "Skill descriptions are cut short" in the same docs):

```text
<Verb phrase: what the skill does>. Use when <one trigger per distinct branch>.
```

## Splitting by invocation

Split off a model-invoked skill when a distinct leading word that you use in
your prompts should trigger it on its own, or when another skill must reach
it. You pay context load for the new always-loaded description, so that
independent reach must be worth the cost.

## Router skills

When user-invoked skills multiply past what you can remember, a **router skill**
cures that piled-up cognitive load. A router skill is one user-invoked skill
that names the others and when to reach for each. A router skill can only hint
at the others, never fire them, because their descriptions never reach the
agent.
