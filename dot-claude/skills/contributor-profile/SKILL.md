---
name: contributor-profile
description: Profile the author of an external pull request from public GitHub activity before anyone checks the PR out. Use when a PR author has no merged PR in the repo, or when a reviewer asks who a contributor is.
---

# Contributor profile

The profile reads the author's public GitHub record and ends in one of three
readings. It is read-only: every command is a `gh` GET or search call, and
none of them touches the PR's code. The reading informs the triage verdict
and never replaces the static review of the diff.

## Collect

Set `L` to the author's login and `SINCE` to the date 30 days ago.

1. **Account:** age, size and type.

   ```bash
   gh api users/$L \
     --jq '"created=\(.created_at) repos=\(.public_repos) followers=\(.followers)"'
   ```

2. **Volume:** PRs opened in the last 30 days, PRs still open, PRs merged,
   and PRs merged into repos the author does not own.

   ```bash
   for q in "author:$L is:pr created:>=$SINCE" "author:$L is:pr is:open" \
            "author:$L is:pr is:merged" "author:$L is:pr is:merged -user:$L"; do
     printf '%-45s ' "$q"; gh api -X GET search/issues -f q="$q" --jq .total_count
   done
   ```

3. **Breadth and template:** the repos and titles of the recent PRs. Count
   the distinct repos and look at the title shapes.

   ```bash
   gh search prs --author $L --created ">=$SINCE" --limit 100 \
     --json repository,title --jq '.[] | "\(.repository.nameWithOwner)\t\(.title)"'
   ```

4. **History here:** the author's merged PRs in this repo, then all their
   PRs and issues here. The second count includes the PR under review.

   ```bash
   for q in "author:$L repo:<owner/repo> is:pr is:merged" \
            "author:$L repo:<owner/repo>"; do
     printf '%-45s ' "$q"; gh api -X GET search/issues -f q="$q" --jq .total_count
   done
   ```

## Read

- **MASS-SUBMITTER:** dozens of PRs in 30 days across many unrelated repos,
  most still open, one title template, and few merges outside the author's
  own repos. An old account with many repos does not offset this pattern.
- **ESTABLISHED:** merges into repos the author does not own, spread over
  time, with a normal open share.
- **UNKNOWN:** too little activity to read either way.

## Report

One paragraph with the numbers from each step, then the reading on its own
line. Say which signal decided it.
