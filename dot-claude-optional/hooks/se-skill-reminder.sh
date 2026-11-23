#!/usr/bin/env bash
# SessionStart: in code projects, remind model to load /software-engineering.
# Fires on startup/resume/clear/compact, so the reminder survives compaction.

is_code_project=0

if [ -e .git ]; then
    for marker in pyproject.toml setup.py package.json Cargo.toml Makefile; do
        if [ -f "$marker" ]; then
            is_code_project=1
            break
        fi
    done
fi

[ "$is_code_project" -eq 0 ] && exit 0

context="This directory is a code project. Load /software-engineering before you write, debug, or edit code, and /git-workflow before you author a commit, unless the skill is loaded."

if [ -e .git ] && [ ! -f CLAUDE.local.md ]; then
    context="$context This repo has no CLAUDE.local.md. Offer /onboard-a-project before the first substantive work, unless you offered it in this session."
fi

printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$context"
