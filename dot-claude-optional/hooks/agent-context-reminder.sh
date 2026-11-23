#!/usr/bin/env bash
# PreToolUse hook (matcher Edit|Write): on an edit of an agent context file,
# reminds Claude to load writing-for-agents if it decides the file's content.
# Emits additionalContext JSON, which Claude reads next to the tool result.

file=$(jq -r '.tool_input.file_path // empty')
base=$(basename "$file")

hit=""
case "$base" in
    SKILL.md|CLAUDE.md|CLAUDE.local.md|AGENTS.md) hit=1 ;;
esac
case "$file" in
    */.claude/agents/*.md|*/.claude/output-styles/*.md) hit=1 ;;
esac

[[ -n "$hit" ]] || exit 0

msg="$base is an agent context file. If you decide its content, load /writing-for-agents before the edit, unless it is loaded. A specified edit or a tiny edit does not need the skill."

jq -n --arg ctx "$msg" '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext: $ctx}}'
