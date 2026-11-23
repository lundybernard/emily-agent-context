#!/usr/bin/env bash
# PreToolUse hook (matcher Edit|Write): reminds Claude of the unit-test
# idioms when it edits a Python test file.
# Emits additionalContext JSON, which Claude reads next to the tool result.

file=$(jq -r '.tool_input.file_path // empty')
base=$(basename "$file")

[[ "$base" == *_test.py || "$base" == test_*.py ]] || exit 0

refs='~/.claude/skills'
msg="$base is a Python test file. Before the edit, read"
msg+=" $refs/software-engineering/references/unit-test-idioms.md and then"
msg+=" $refs/python-style/references/unit-test-idioms-py.md, unless you have"
msg+=" read both in this session. A unit test imports only the module under"
msg+=" test and reaches each collaborator through that module. If a type"
msg+=" checker flags that import, keep the import and put the checker's"
msg+=" suppression comment on the test line. The module under test"
msg+=" re-exports a name only when the name belongs to its public API."

jq -n --arg ctx "$msg" \
  '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext: $ctx}}'
