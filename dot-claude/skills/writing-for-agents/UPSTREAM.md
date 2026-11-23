# Upstream

This file records where the skill comes from and how the local copy differs.
`SKILL.md` does not link it, so no agent loads it.

## Source

- Repository: <https://github.com/mattpocock/skills>
- Path: `skills/productivity/writing-for-agents`
- Commit: `321658273c` (`321658273cb1d20b76026717d027d505790106d4`,
  2026-08-19)
- Licence: MIT. [`LICENSE`](LICENSE) holds the upstream text.
- Install date: 2026-08-21, as a verbatim copy of `SKILL.md`,
  `SKILL-MECHANICS.md`, and `agents/openai.yaml`.

## Local changes

Before the context audit of 2026-11-11:

- 2026-08-26: the description names more file types: `CLAUDE.local.md`,
  agent definitions, memory files, and output styles.
- 2026-08-28: Pruning gains the bullet on teleological rationale.
- 2026-10-09: a restatement of `SKILL.md` and `SKILL-MECHANICS.md` in the
  ASD-STE100 register, with the same rules. An upstream patch does not apply
  by diff.

From the context audit of 2026-11-11, landed on 2026-11-12:

- No-op test: an intensifier is a no-op; raise the demand of the completion
  criterion instead; keep scoped finishing text for an observed early stop.
- Completion criteria: a fork is not a context boundary.
- `SKILL-MECHANICS.md`, Invocation: three invocation states, `paths:`, and
  `skillOverrides` with `"name-only"`.
- `SKILL-MECHANICS.md`, Router skills: a user-invoked description never
  reaches the agent.
- `SKILL-MECHANICS.md`: a new Frontmatter section, and the `SKILL.md` pointer
  names the frontmatter fields.
- Negation: keep a prohibition for a recurring failure or a real constraint,
  with its scope and reason.
- Pruning: the bar for duplication depends on the load.
- Pruning, teleological rationale: the rule names its scope; provenance,
  events, and dated states go to the record; memory files are exempt.
- No-op test: grade against the weakest model that loads the file; context
  that only the author knows is never a no-op.
- Information hierarchy: one-level links, a contents list past 100 lines, the
  key instructions first, and standing instructions.
- Information hierarchy: enforcement below the ladder, with the Claude Code
  hook output facts.
- Sprawl: the vendor line numbers; each cut names its no-op, duplicate, or
  stale line.
- Leading words: rules at normal volume; emphasis as a tested fix; exceptions
  stated.
- A new Examples section: a fixed shape, a known target, and open-ended work.
- Pruning: a no-op pass with a probe when the model changes.
- Pruning: a file meant for sharing holds no personal or machine content.
- A new `FILE-TYPES.md`, with a pointer in `SKILL.md`.
- `LICENSE`, this file, and the `license` and `metadata` frontmatter keys.
- A review list after the intro.
- No-op test: run it in a fresh context.
- Demand: an exhaustive bar also needs a stop.
- Leading words: the closing exhortation is cut.
- `agents/openai.yaml` stays unchanged, for Codex users.
- `SKILL.md` gains a top-level heading, for the Markdown lint gate.

After the behaviour probe of these edits, landed on 2026-11-12:

- Examples, fixed shape: the template is the only instance of the shape; a
  literal sample from the source becomes the template; the illustrative label
  belongs to the known-target case only.
- Four sentences without a measured effect are cut: the "only rule that ever
  existed" sentence, the author-context sentence of the no-op test, the
  standing-instructions sentence, and the preload sentence in
  `SKILL-MECHANICS.md`.
- Pruning order: the no-op bullets and the sharing rule move to the front of
  the section, and the model-change pass moves to the end of the file.
- The description and the Frontmatter rule follow the Claude Code skills
  docs: what the skill does, then "Use when", with a template; the template
  for a project-skill description in `FILE-TYPES.md` follows the same shape.

Written on 2026-11-12, after the owner took memory files out of the scope of
the skill:

- The description and the `FILE-TYPES.md` pointer in `SKILL.md` no longer
  name memory files.
- Pruning, teleological rationale: the exemption for memory files and lessons
  logs is cut, and the record is named as "outside the document", with issues
  and git history as its examples.
- `FILE-TYPES.md`, Memory files: the loading facts stay, the index-line rule
  and its 150-character limit are cut, and one sentence states that the skill
  does not govern the style of a memory.

Written on 2026-11-12, a slim pass. Each cut removes a restatement, a
duplicate, exposition, a no-op, or a cached fact. No rule changes its meaning:

- Intro: the "packaging differs" sentence is cut, and the definition of
  "predictable" takes one sentence.
- Context pointers: "is the same object", the "two jobs" lead-in, and the
  second half of the one-trigger bullet are cut.
- The two loads: the context-load examples fold into the definition, and
  "where human judgement does not matter" becomes "elsewhere".
- Information hierarchy: "the two types mix freely", the second definition of
  in-file reference, and "that tension is the whole decision" are cut, and the
  disclosed-reference tier loses "this tier ranges from".
- Progressive disclosure: the two statements of its purpose merge into one
  closing sentence.
- Co-location: the "reads like documentation" test is cut.
- Clarity: "the clarity of the criterion is the resistance" and "defend in
  this order" are cut.
- Demand: the restatement for an all-reference document merges into the
  sentence before it.
- When to split, by sequence: the conditions point at Clarity, and the merge
  warning stays.
- Leading words: "accumulates a distributed definition", the "execution" and
  "invocation" labels, and the lead-in to the two refactor cases are cut or
  shortened.
- Pruning, single source of truth: "the accidental inverse of a leading word"
  becomes "a leading word is not a duplicate".
- Pruning, relevance: "shorter documents are easier to keep relevant" and the
  "core down" sentence are cut.
- `SKILL-MECHANICS.md`: the intro takes one sentence; the "top-level context
  pointer" sentence, "is the index that", the two navigation sentences of
  Splitting by invocation, and one of three statements that a user-invoked
  description never reaches the agent are cut.
- `FILE-TYPES.md`: the "read the section for your file" sentence and the fact
  that `CLAUDE.md` content arrives as a user message are cut. The docs page
  that the section names states that fact.
- `FILE-TYPES.md`, Project skills: the reach list merges into placement
  questions 3 to 6, the second statement of where a skill loads is cut, and
  the "earns" sentence loses the half that repeats question 5.

Written on 2026-11-12, three fixes from the second behaviour probe:

- `SKILL-MECHANICS.md`, Frontmatter, and `FILE-TYPES.md`, Project skills:
  each description template takes one placeholder for a list, in place of a
  fixed count of slots, because writers filled every slot. The usual trigger
  branches of a project skill move from its template to the prose.
- Information hierarchy: the standing-instructions sentence returns, because
  its seed lost hits after the cut.
- The `SKILL-MECHANICS.md` pointer in `SKILL.md`: the trigger names the
  `SKILL.md` file, and the pointer states that the rules are skill-only and
  not repeated in `SKILL.md`, because reviewers of a plain skill did not open
  the file.

Written on 2026-11-12, after the owner set the target reader (see "Target
reader"). The cuts remove a rule that the target reader follows with no text,
or explanation that served a weaker reader. The list also holds one addition,
one repair, and three corrections:

- Intro: one sentence pair states the target reader.
- Negation, kept prohibition: a stop is added, because reviewers rewrote a
  prohibition that already met the rule.
- Context pointers: "so different runs take different paths" is cut.
- The two loads: "The human is the index" is cut.
- Progressive disclosure: the three sentences on buried steps, the coin-flip,
  and the variance lever take one sentence.
- Clarity: the mechanism of premature completion takes one clause, and the
  fork and inline-call facts take one sentence.
- Demand: the two sentences on legwork are cut, and the term leaves the skill.
- Co-location and Sprawl: two sentence pairs merge, with the same words.
- Leading words: "The agent thinks with it", the second statement of the
  priors reason, and the "anchors twice" paragraph are cut; the shared-word
  rule stays in one sentence.
- Leading words, refactor cases: one case moves inline, and the _red_ case is
  cut.
- Examples intro: the sentence on checking each example is cut.
- No-op test, intensifier: the second reason and the redirect to the
  completion criterion are cut.
- Pruning, teleological rationale: "a lessons log" returns as a place for
  provenance.
- Pruning, relevance: the two sediment sentences take one.
- `SKILL-MECHANICS.md`: Splitting by invocation, Router skills, and the
  shared-reference paragraph each lose one sentence of explanation.
- `FILE-TYPES.md`: the intro states that the Memory files section holds no
  writing advice.
- Change gate, in this file: the probe gates on the model that does the real
  work with the skill.

## Target reader

On 2026-11-12, the owner set the target reader of the skill: the Opus-class
agents and the main thread, which ran Opus 5.5 and Fable 5.2 on that date. A
Sonnet agent applies a specified edit to a context file and does not decide
its content, so its defaults do not count when this skill is pruned.

## Local rules

These rules come from the owner's experience, not from upstream or from the
vendor docs:

- Examples: a placeholder for each value that changes per use.
- Pruning: the teleological rationale.
- Pruning: a context file holds facts, and events and dated states go to the
  record.
- Pruning: the rule for files meant for sharing.

## Docs check

On 2026-11-12, the writer of the audit edits checked these Claude Code facts
against the pages below, at Claude Code 2.1.322: every loading fact in
`FILE-TYPES.md`, the Invocation and Frontmatter facts in `SKILL-MECHANICS.md`,
and the hook, compaction, and fork facts and the 200-line and 500-line numbers
in `SKILL.md`. The skill's other vendor claims rest on the audit's own
sources.

- <https://code.claude.com/docs/en/memory>
- <https://code.claude.com/docs/en/sub-agents>
- <https://code.claude.com/docs/en/skills>
- <https://code.claude.com/docs/en/output-styles>
- <https://code.claude.com/docs/en/tools-reference>
- <https://code.claude.com/docs/en/hooks>

## Change gate

A behaviour probe gates each change to this skill. An agent other than the
writer runs fixed tasks in a fresh context, on the model that does the real
work with the skill, with the text before and after the change, and a second
grader scores the results blind. A change lands only when the probe shows its
effect and no loss on the control items.

## At each audit

Check upstream for new ideas. Read the history of the upstream path since the
commit above, and port each idea that fits by hand, because the local
restatement blocks a patch.
