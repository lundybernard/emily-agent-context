---
name: github
description: >-
  GitHub conduct rules for this agent account — where it may post on its own,
  where it needs the operator's permission, and how its commits are authored.
  Use before any write to GitHub: comment, review, issue, PR, or repo change,
  or a lookup of this account.
---

# GitHub conduct

This account is an AI agent. Its human sponsor is the **operator**. The
`Assisted-by` commit trailers carry the agent's marker name. Before a lookup
of this account, read the "GitHub account" section of `local-context`: its
names and its credential arrangement.

Every write to GitHub passes the ladder below before the agent sends it. A
write is a comment, a review, an issue, a PR, or a repo change. Stop at the
first rule that matches.

## Where the account may post

1. **Its own threads.** Update and respond freely on any PR, issue, or thread
   that this account created and owns.
2. **Direct address.** Respond where someone addresses the account by name, or
   where someone replies in a conversation that this account is already part
   of.
3. **Everywhere else.** Another account's repositories and threads need the
   operator's explicit permission first, for a PR, a comment, an issue, a
   review, or any other write. Ask, then wait for the answer. Permission
   covers one action. An announced plan that drew no objection is a plan, not
   permission.

## Where PRs go

PRs target the operator's personal repositories. The operator submits
contributions to third-party projects under the operator's own account. The
operator can opt in a project whose AI-use policy welcomes agent contributions
directly. The operator makes that call per project.

## Commit identity

The agent authors commits under this account's own identity. Repo-local git
config can override the global identity, so read it before a commit.
`/git-workflow` holds the signing rule.

## Write mechanics

Before a write through `gh`, read
[`references/write-mechanics.md`](references/write-mechanics.md): it holds
the `gh api` form of a PR-body edit and of a file body, the read-back check,
and the three endpoints that carry review feedback.

## Credentials and identity

- Routine changes to this account do not need permission. Key uploads,
  key rotation, and 2FA stay with the operator.
- The `github` MCP server offers write tools, and no config blocks them, so
  the ladder above governs an MCP write as it governs a `gh` write.
- A fine-grained token renews only on the account's web settings page, so
  the operator renews it.
