#!/usr/bin/env bash
# Claude Code subagent status rows (settings.json "subagentStatusLine").
# Replaces each agent-panel row below the prompt with:
#   [✓ ]<agent>: <assignment> | [<model>·<effort>] | <pct>% <tok>k | <live activity>
# agent      = .agentType, the subagent type (Claude Code 2.1.293 and later).
#              An empty or absent .agentType falls back to the
#              "<Agent Name>: " prefix of .description.
# assignment = .description without a prefix equal to <agent>.
# activity   = .label — updates as the agent works ("Updating PR #46 body ...").
#
# Input: one JSON object on stdin with .columns and .tasks[] (see
# https://code.claude.com/docs/en/statusline.md#subagent-status-lines).
# Output: one JSON line {"id": ..., "content": ...} per overridden row.
# A task missing .model/.contextWindowSize (unresolved model, or an older
# Claude Code on another machine) gets no line, which keeps its default row.
#
# Companion to statusline-command.sh — same palette, same " | " separator,
# same ~/.claude/.statusline-theme override hook, same %-before-size order
# as its cache/ctx line. No cache%: the per-task payload has no cache stats.

input=$(cat)
columns=$(echo "$input" | jq -r '.columns // 80')
case "$columns" in ''|*[!0-9]*) columns=80 ;; esac

normal_white='\033[0;37m'
bold_yellow='\033[1;33m'
reset='\033[00m'

# Theme: same graded temperature palette as statusline-command.sh, and the
# same ~/.claude/.statusline-theme override file.
temp_cool='\033[1;32m'       # bold green
temp_warm='\033[1;33m'       # bold yellow
temp_hot='\033[38;5;208m'    # 256-color orange
temp_crit='\033[1;31m'       # bold red
title_color='\033[1;36m'     # aqua (task title, matches session-name title)
status_ok_color='\033[1;32m' # bold green (✓ on completed rows)
theme_file="$HOME/.claude/.statusline-theme"
[ -f "$theme_file" ] && . "$theme_file"

# temp_color VALUE T1 T2 T3 — echo the palette color for VALUE against
# ascending-heat thresholds: <=T1 cool, <=T2 warm, <=T3 hot, else crit.
temp_color() {
    if [ "$1" -le "$2" ]; then printf '%s' "$temp_cool"
    elif [ "$1" -le "$3" ]; then printf '%s' "$temp_warm"
    elif [ "$1" -le "$4" ]; then printf '%s' "$temp_hot"
    else printf '%s' "$temp_crit"
    fi
}

sep="$(printf "${normal_white} | ${reset}")"

# One jq pass over all tasks: id, agent type, description, model, effort,
# status, raw token count, pct of context window, "N.Nk" token string,
# live activity label.
# Fields join on U+001F (unit separator): a non-whitespace IFS char, so
# `read` preserves empty fields (tab IFS would collapse them and shift
# every later field).
echo "$input" | jq -r '
  .tasks[]? | [
    .id,
    ((.agentType // "") | gsub("[\t\n\r]"; " ")),
    ((.description // .label // .type // "agent") | gsub("[\t\n\r]"; " ")),
    (.model // ""),
    ((.effort // "") | tostring),
    (.status // ""),
    (.tokenCount // 0 | tostring),
    (if (.contextWindowSize // 0) > 0
       then ((.tokenCount // 0) * 100 / .contextWindowSize | round | tostring)
       else "-1" end),
    ((.tokenCount // 0) / 1000 * 10 | round / 10 | tostring),
    ((.label // "") | gsub("[\t\n\r]"; " "))
  ] | join("\u001f")
' | while IFS=$'\x1f' read -r id agent desc model effort status tok pct tok_k label; do
    # Degrade: unresolved model or missing window size — keep the default row.
    [ -n "$model" ] && [ "$pct" -ge 0 ] || continue

    # Short model name: claude-sonnet-5 -> sonnet
    case "$model" in
        *fable*)  m=fable ;;
        *opus*)   m=opus ;;
        *sonnet*) m=sonnet ;;
        *haiku*)  m=haiku ;;
        *)        m=$model ;;
    esac

    # Status prefix: nothing while running, green ✓ when completed, and the
    # raw status word for anything unexpected so it stays visible.
    glyph_plain=""
    glyph_seg=""
    case "$status" in
        running|'') ;;
        completed) glyph_plain="✓ "
                   glyph_seg="$(printf "${status_ok_color}✓ ${reset}")" ;;
        *)         glyph_plain="${status} "
                   glyph_seg="$(printf "${bold_yellow}${status} ${reset}")" ;;
    esac

    # .label equals .description until the agent's first status update.
    [ "$label" = "$desc" ] && label=""

    # Title "<agent>: <assignment>"; a description prefix equal to the agent
    # is dropped so the name shows once.
    if [ -z "$agent" ]; then
        case "$desc" in *': '*) agent="${desc%%: *}" ;; esac
    fi
    title="$desc"
    if [ -n "$agent" ]; then
        assignment="${desc#"$agent: "}"
        title="${agent}${assignment:+: $assignment}"
    fi

    tok_color=$(temp_color "$tok" 100000 200000 300000)  # main line's cost proxy
    pct_color=$(temp_color "$pct" 49 69 84)             # window fill

    # Plain prefix mirror (no ANSI) drives the columns budget for the label.
    effort_plain=""
    [ -n "$effort" ] && effort_plain="·${effort}"
    plain="${glyph_plain}${title} | [${m}${effort_plain}] | ${pct}% ${tok_k}k | "
    avail=$(( columns - ${#plain} - 2 ))
    if [ "$avail" -lt 0 ]; then avail=0; fi
    if [ "${#label}" -gt "$avail" ]; then
        if [ "$avail" -gt 1 ]; then
            label="${label:0:$(( avail - 1 ))}…"
        else
            label=""
        fi
    fi

    effort_seg=""
    [ -n "$effort" ] && effort_seg="$(printf "${bold_yellow}·${effort}${reset}")"
    content="${glyph_seg}$(printf "${title_color}%s${reset}" "$title")"
    content="${content}${sep}$(printf "${normal_white}[%s${reset}" "$m")${effort_seg}$(printf "${normal_white}]${reset}")"
    content="${content}${sep}$(printf "${pct_color}%s%%${reset} ${tok_color}%sk${reset}" "$pct" "$tok_k")"
    [ -n "$label" ] && content="${content}${sep}$(printf "${normal_white}%s${reset}" "$label")"

    jq -cn --arg id "$id" --arg content "$content" '{id: $id, content: $content}'
done
