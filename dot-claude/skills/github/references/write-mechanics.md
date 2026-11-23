# GitHub write mechanics

Each bullet states a fact of `gh` or of the GitHub REST API that a write
through `gh` depends on.

- **PR body or title**: edit it through REST, not with `gh pr edit`:
  `gh api -X PATCH repos/<owner>/<repo>/pulls/<n> -F body=@<file>`.
- **File body**: `-F body=@<file>` sends the content of the file, and
  `-f body=@<file>` sends the literal string `@<file>`. `--input <file>`
  sends the file as the whole request payload, so it does not replace
  `-F`. After every write, read the object back and compare it with what
  you sent, for example
  `gh api repos/<owner>/<repo>/pulls/<n> --jq '.body[0:60]'`, because a
  write of the wrong text still returns success.
- **Review feedback**: feedback on a PR arrives on three endpoints:
  `pulls/<n>/reviews` (each review, with its state and its body),
  `pulls/<n>/comments` (the comments on diff lines), and
  `issues/<n>/comments` (the comments on the PR as a whole). Read all
  three before you answer a review, because a finding can arrive on any
  one of them.
