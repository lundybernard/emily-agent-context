# Changelog

Each entry is one export, newest first. The group numbers are the import
groups of `IMPORT.md`.

## 2026-12-14

### How to update

1. Run `git pull` in your clone.
2. Do each item of "Action needed".
3. Pick the changes below that you want.
4. Tell your agent: "Read `IMPORT.md`, Updates, and walk me through it."

### Action needed

None.

### Group 1: Base

- An agent puts task detail and environment detail into its report.
- The skill listing shows `local-context` by name only, as it shows
  `universal`, because `CLAUDE.md` imports the full text of both.

### Group 2: Git and GitHub

- At the baseline, an agent also runs the Markdown lint and the lint of
  the language skill on each file that the branch edits.
- Each file that the branch edits and that fails that lint on the base
  gets its lint pass in a `lint:` commit ahead of the change, and that
  commit holds no other change.
- A lint finding on the base in a file that the branch does not edit stops
  the branch, as a failing test does.
- The lint pass comes first also for a file that the branch first edits
  during the build.

### Group 3: Code

- An agent names the kind of PR before the first edit of a task, not
  before the first commit.
- A class that represents one change to stored data takes the noun of that
  change, such as `Addition` or `Completion`.
- A lint diff between the base and the tip does not cover the Markdown and
  language lint of a file that the branch edits, because that file must
  lint clean.
- The `tdd` skill also loads for a small refactor that the existing tests
  prove.

### Group 4: Language slot

- Inside a Python package, an agent imports a sibling module by a relative
  path, and a test, a script, or a module that runs as a script imports by
  the absolute name.

### Group 5: Writing

- A work order states a lint gate as a clean result on each file that the
  change edits, never as a comparison with the base.
- A final review checks that each file with a lint finding on the base has
  its lint pass in a `lint:` commit ahead of the change.

### Group 7: Agents

- The Reviewer starts every report, not only a final review on the mid
  agent model, with one line that states the model id from its own system
  prompt and the level of the order.
- The Reviewer writes its "Needs a Tron review" list in one of two forms:
  one item per possible security problem, or the line "None seen. Security
  not judged." alone.
- The Reviewer puts each security remark into an item of that list, never
  into a note after "None seen".
- The Engineer loads `pr-crafting`, runs its baseline, and names the kind
  of PR before its first edit, not before its first commit.
- The Engineer puts task detail and environment detail into its report,
  and The Mechanic puts task detail into its report.

### Import guide and repository

- `IMPORT.md` names `local-context` beside `universal` among the core
  fragment keys.

## 2026-12-09

### How to update

1. Run `git pull` in your clone.
2. Do each item of "Action needed".
3. Pick the changes below that you want.
4. Tell your agent: "Read `IMPORT.md`, Updates, and walk me through it."

### Action needed

- **Names and pronouns (group 1).** Copy the new "Names and pronouns"
  section of the `local-context` starter into your own `local-context`,
  because an update never overwrites your copy. Fill in the name of your
  main-thread agent and your pronouns, and move your marker name there from
  "GitHub account".

### Group 1: Base

- The main-thread agent calls itself The Orchestrator, or the name that
  `local-context` sets in its place.
- Every agent refers to the user with the pronouns that `local-context`
  sets, and the default is they/them.
- The main thread signs its `Assisted-by` line with the name of the
  main-thread agent as its marker name.

### Import guide and repository

- The import agent refers to every person in gender-neutral words.
- The import agent asks once, at setup, whether the user keeps the default
  name and the neutral pronouns or picks their own.
- `README.md` states the intended use: a public log that you read, and take
  specific changes from by hand with `IMPORT.md`.
- `README.md` describes the feedback route: issues and pull requests are
  welcome, and each pull request gets a review and a security review.
- The repository carries the MIT License in `LICENSE`.

## 2026-12-08

### How to update

1. Run `git pull` in your clone.
2. Do each item of "Action needed".
3. Pick the changes below that you want.
4. Tell your agent: "Read `IMPORT.md`, Updates, and walk me through it."

### Action needed

- **Todo app (group 12).** The `todo` skill now needs an installed `btodo`
  that has the `skill` command. With an older `btodo`, the skill stops and
  reports a stale install.
- **Models (groups 1, 5, 7).** Every file now names a model by its tier,
  such as "strong agent model". Check the table in `IMPORT.md`, Models.
  Then copy the new "Models" section of the `local-context` starter into
  your own `local-context`, because an update never overwrites your copy.

### Group 1: Base

- The main thread guards only the steps that cannot be undone.
- The main thread looks on disk for a project skill of a repo before its
  first order in that repo.
- The main thread orders a merge and a ref delete as two separate orders.
- The main thread orders each final review and each outside PR review from
  The Reviewer on the strong agent model.
- After a final review, the main thread checks that each fix answers a
  finding, and it orders a new review for a larger fix.
- The main thread lets an order skip The Engineer's in-cycle review only
  for commits that never ship.
- After each run, the main thread reads the usage line and the "Order
  feedback" section, and it improves its next order of that kind.
- An agent that reads a third-party site follows the new "Web conduct" section
  of `universal`: it changes nothing on the site, and it stops its requests to a
  host after a 403 or 429.

### Group 2: Git and GitHub

- An agent writes a breaking-change footer as `BREAKING-CHANGE:`, so that
  git still reads the trailer block.
- An agent makes a scratch clone of a shared repo with `--no-hardlinks` or a
  `file://` URL, and never runs `chmod -R` on it.
- An agent combines its commits into one commit per change before the first
  push for review.
- A PR body states exactly what each proof script tests.
- The reviewer notes of a PR name the sites that a reformat commit cleared.

### Group 4: Language slot

- An agent puts a tool that the user orders from conda-forge in the conda
  table, and it reports the tool as a departure from the template.
- The lint task names each Python script without a `.py` suffix, because
  `ruff check` skips such a file in a folder.
- An agent sets `precision = 2` beside a coverage floor.

### Group 5: Writing

- An order to The Engineer states its difficulty, its commit count, its
  token target, and its tool-call cap.
- Every order ends with the "Order feedback" rider.
- An order to a smaller model that reads the web carries the web-conduct
  rule.
- An order names only files that exist and that the task needs.
- A review order names its level in its first line.
- A final review also checks each requirement that the order states.

### Group 7: Agents

- The Engineer ends each round that adds PR commits with an in-cycle review,
  and only a rename, a typo, or a one-line fix with a test is exempt.
- The Engineer calls the advisor once per batch of small tasks, and during
  a known procedure only on a stop or a deviation.
- The Reviewer applies the final review lenses only in a final review.
- The Reviewer writes "Security not judged" when it saw no security problem.
- The Investigator marks evidence that does not name its version or model.
- The Researcher runs each Wayback Machine lookup itself, one at a time.
- The Researcher obeys a site block that its memory records, from the first
  request of a new task.
- The Scout writes scratch files in its own scratch directory, and it leaves
  Wayback Machine lookups to its caller.
- An outside PR review goes to The Reviewer, not to Tron.

### Group 10: Status line

- The context size changes colour at 100k, 200k, and 300k tokens, and it
  shows a fire alarm from 385k.
- On an account without a five-hour limit, the status line shows `[∞]` in
  place of the five-hour bar.

### Group 11: Subagent rows

- Each agent row uses the same colour bands and the same fire alarm as the
  status line.

## 2026-11-23

First exports: the core groups 1 to 8 and the optional groups 9 to 11, then
the `todo` skill (group 12) with its refill convention.

<!-- markdownlint-configure-file {"MD024": {"siblings_only": true}} -->
