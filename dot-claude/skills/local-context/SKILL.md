---
name: local-context
description: >-
  Private context of this machine and this account, for every agent.
---

# Local context

This file adds the facts of this machine and this account to `universal`.

## Machine

This section holds the agent's account, the admin, shared paths, and time zone.

## GitHub account

This section holds the agent's GitHub login and credential setup.

## Names and pronouns

The shared files call the main-thread agent The Orchestrator, and they refer
to the user as "the user" or "they". This section holds the choices of this
account, so that the shared files stay neutral.

- Main-thread agent name: The Orchestrator. The main thread uses this name
  in place of The Orchestrator, and its `Assisted-by` bracket carries this
  name as its marker name.
- Pronouns for the user: they/them. Every agent refers to the user with
  these pronouns.

## Models

The shared files name a model by its tier. This table binds each tier to a
`model` value of this account. A rule that names a tier means the value in
this table, and a dispatch that sets `model` to a tier passes that value.

| Tier | Meaning | `model` value |
| --- | --- | --- |
| main-thread model | the model of the user's session | the `model` setting |
| strong agent model | the most capable model for an agent | `opus` |
| mid agent model | a cheaper model for bounded work | `sonnet` |
| small fast model | the cheapest and fastest model | `haiku` |

The `model:` line of each file in `agents/` names one of these values.
Change a value here and in those lines together.
