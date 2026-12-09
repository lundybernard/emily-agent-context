#!/usr/bin/env bash
# Claude Code status line — five-line layout (emit order):
#   Line 1: user@host | ~/short/path | 🐍 (conda_env)
#   Line 2: session_name | 🌿 branch +N ~N ?N  (each segment omitted when not applicable)
#   Line 3: model name [· effort] [· style:X]
#   Line 4: 🧮 cache% | ctx-size [pct%███···time-to-reset]  (5h limit; ∞ without one)
#   Line 5: [···███│███···time-to-reset] weekly Fable-vs-rest balance gauge
#
# Color scheme (matches PS1):
#   conda env              : normal white  \033[0;37m
#   git branch             : bold green   \033[1;32m
#   user@host              : bold blue    \033[1;34m
#   directory              : bold magenta \033[1;35m
#   separators / labels    : normal white  \033[0;37m
#   git dirty indicators   : bold yellow  \033[1;33m
#   reset                  : \033[00m

input=$(cat)
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
model=$(echo "$input" | jq -r '.model.display_name // empty')
model_id=$(echo "$input" | jq -r '.model.id // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
cache_read=$(echo "$input" | jq -r '.context_window.current_usage.cache_read_input_tokens // empty')
cache_create=$(echo "$input" | jq -r '.context_window.current_usage.cache_creation_input_tokens // empty')
total_input=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')
window_size=$(echo "$input" | jq -r '.context_window.context_window_size // empty')
rate_5h=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
rate_5h_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
rate_7d=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
rate_7d_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
output_style=$(echo "$input" | jq -r '.output_style.name // empty')
vim_mode=$(echo "$input" | jq -r '.vim.mode // empty')
session_id=$(echo "$input" | jq -r '.session_id // empty')
pr_number=$(echo "$input" | jq -r '.pr.number // empty')
pr_url=$(echo "$input" | jq -r '.pr.url // empty')
pr_review=$(echo "$input" | jq -r '.pr.review_state // empty')

# Conda environment (set by conda activate in the outer shell)
conda_env="${CONDA_DEFAULT_ENV:-}"

bold_green='\033[1;32m'
bold_blue='\033[1;34m'
normal_white='\033[0;37m'
bold_magenta='\033[1;35m'
bold_yellow='\033[1;33m'
reset='\033[00m'

# ---------------------------------------------------------------------------
# Theme: universal temperature palette (cool -> warm -> hot -> crit) used by
# every graded indicator (5h bar, reset countdown, cache hit %, ctx size), plus
# the weekly-gauge pair. Override any of these in ~/.claude/.statusline-theme
# (sourced below), e.g.:  temp_crit='\033[38;5;198m'
# ---------------------------------------------------------------------------
temp_cool='\033[1;32m'       # bold green
temp_warm='\033[1;33m'       # bold yellow
temp_hot='\033[38;5;208m'    # 256-color orange
temp_crit='\033[1;31m'       # bold red
temp_fire='\033[1;91m'       # bright red (beyond crit: the ctx fire alarm)
gauge_fable='\033[38;5;117m' # light blue (weekly gauge, Fable side)
gauge_other='\033[38;5;212m' # pink (weekly gauge, all-models side)
title_color='\033[1;36m'     # aqua (session-name title on line 2)
theme_file="$HOME/.claude/.statusline-theme"
[ -f "$theme_file" ] && . "$theme_file"

# temp_color VALUE T1 T2 T3 — echo the palette color for VALUE against
# ascending-heat thresholds: <=T1 cool, <=T2 warm, <=T3 hot, else crit.
# Inverse indicators (where high is good) pass an inverted value.
temp_color() {
    if [ "$1" -le "$2" ]; then printf '%s' "$temp_cool"
    elif [ "$1" -le "$3" ]; then printf '%s' "$temp_warm"
    elif [ "$1" -le "$4" ]; then printf '%s' "$temp_hot"
    else printf '%s' "$temp_crit"
    fi
}

# reset_remaining EPOCH — echo the seconds left until EPOCH (Unix seconds).
# Echo nothing when EPOCH is absent, not a number, or already past.
reset_remaining() {
    case "$1" in ''|*[!0-9]*) return ;; esac
    local secs_left=$(( $1 - $(date +%s) ))
    [ "$secs_left" -gt 0 ] && printf '%s' "$secs_left"
}

# reset_countdown SECONDS — echo the countdown label: "3d5h" from one day,
# "1h59m" below one day, "45m" below one hour.
reset_countdown() {
    local d=$(( $1 / 86400 ))
    local h=$(( ($1 % 86400) / 3600 ))
    local m=$(( ($1 % 3600) / 60 ))
    if [ "$d" -gt 0 ]; then printf '%sd%sh' "$d" "$h"
    elif [ "$h" -gt 0 ]; then printf '%sh%sm' "$h" "$m"
    else printf '%sm' "$m"; fi
}

sep="$(printf "${normal_white} | ${reset}")"

# Segments relocated to line 4 (built in their original sections, emitted later)
cache_seg=""
tok_seg=""

session_name=$(echo "$input" | jq -r '.session_name // empty')

# Shorten directory: replace $HOME with ~
dir="${cwd:-$(pwd)}"
home_dir="${HOME:-}"
if [ -n "$home_dir" ]; then
    dir="${dir/#$home_dir/\~}"
fi

# ---------------------------------------------------------------------------
# Line 1: user@host | ~/short/path | 🐍 (conda_env)
# ---------------------------------------------------------------------------
line1=""

user_host="$(whoami)@$(hostname -s)"
line1=""
if [ -n "$conda_env" ]; then
    line1="$(printf "${normal_white}🐍 (${conda_env})${reset}")${sep}"
fi
line1="${line1}$(printf "${bold_blue}${user_host}${reset}")"
line1="${line1}${sep}$(printf "${bold_magenta}${dir}${reset}")"

# ---------------------------------------------------------------------------
# Line 2: session_name (if set) | 🌿 branch +N ~N ?N
#   Each segment is included only when applicable; line is omitted when empty.
# ---------------------------------------------------------------------------
line2=""

# Session name
if [ -n "$session_name" ]; then
    line2="$(printf "${title_color}${session_name}${reset}")"
fi

# Git segment
git_dir="${cwd:-$(pwd)}"
if git -C "$git_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    branch=$(git -C "$git_dir" symbolic-ref --short HEAD 2>/dev/null \
             || git -C "$git_dir" rev-parse --short HEAD 2>/dev/null)

    # Resolve the repo root so ls-files sees the whole tree, not just the
    # current subdirectory (important when cwd is a sub-directory of the repo)
    git_root=$(git -C "$git_dir" rev-parse --show-toplevel 2>/dev/null)
    git_root="${git_root:-$git_dir}"

    # Count staged changes (index vs HEAD)
    staged=$(git -C "$git_root" diff --cached --name-only 2>/dev/null | wc -l | tr -d ' ')
    # Count unstaged changes (worktree vs index), excluding untracked
    unstaged=$(git -C "$git_root" diff --name-only 2>/dev/null | wc -l | tr -d ' ')
    # Count untracked files across the whole repo (not just the cwd subtree)
    untracked=$(git -C "$git_root" ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')

    git_segment="$(printf "${bold_green}🌿 ${branch}${reset}")"

    # PR link badge — OSC 8 hyperlink (clickable in iTerm2/Kitty/WezTerm),
    # colored by review state; bold blue when pending or absent.
    if [ -n "$pr_url" ] && [ -n "$pr_number" ]; then
        case "$pr_review" in
            approved)          pr_color="$temp_cool" ;;
            changes_requested) pr_color="$temp_crit" ;;
            draft)             pr_color="$normal_white" ;;
            *)                 pr_color="$bold_blue" ;;
        esac
        pr_link="$(printf '\033]8;;%s\007%bPR #%s%b\033]8;;\007' "$pr_url" "$pr_color" "$pr_number" "$reset")"
        git_segment="${git_segment}${sep}${pr_link}"
    fi

    indicators=""
    if [ "$staged" -gt 0 ]; then
        indicators="${indicators}$(printf " ${bold_yellow}+${staged}${reset}")"
    fi
    if [ "$unstaged" -gt 0 ]; then
        indicators="${indicators}$(printf " ${bold_yellow}~${unstaged}${reset}")"
    fi
    if [ "$untracked" -gt 0 ]; then
        indicators="${indicators}$(printf " ${bold_yellow}?${untracked}${reset}")"
    fi

    git_segment="${git_segment}${indicators}"

    # Append git segment to line2, separated by " | " if session name was set
    if [ -n "$line2" ]; then
        line2="${line2}${sep}${git_segment}"
    else
        line2="${git_segment}"
    fi
fi

# ---------------------------------------------------------------------------
# Line 3: model detail
#   Format: <display_name>[ · <effort>] [· style:<name>]
#   The payload omits the effort field when the model has no effort levels.
# ---------------------------------------------------------------------------
line3=""

if [ -n "$model" ]; then
    model_label="$model"
    if [ -n "$effort" ]; then
        model_label="${model} · ${effort}"
    fi
    line3="$(printf "${normal_white}${model_label}${reset}")"
fi

# Append output style when it is not the default
if [ -n "$output_style" ] && [ "$output_style" != "default" ]; then
    line3="${line3}$(printf " ${normal_white}· style:${output_style}${reset}")"
fi

# NB: the 5h usage-limit bar is appended to line4 after it is assembled — its
# width scales to the longest other line (see the bar section below line 4).

# Cache hit % — only when both values are present and their sum > 0
if [ -n "$cache_read" ] && [ -n "$cache_create" ]; then
    cache_total=$(( cache_read + cache_create ))
    if [ "$cache_total" -gt 0 ]; then
        cache_pct=$(( cache_read * 100 / cache_total ))

        # Inverse indicator: high hit % is good, so grade the miss rate
        cache_color=$(temp_color $(( 100 - cache_pct )) 25 50 75)

        cache_seg="$(printf "${normal_white}🧮 ${cache_color}${cache_pct}%%${reset}")"
    fi
fi

# ---------------------------------------------------------------------------
# Fable weekly limit %, for the line-5 gauge. The payload has no per-model row.
# A background job reads it from `claude -p "/usage"` into a 5-min TTL cache
# ("epoch pct"). The stale value serves this render. Every fetch stamps the
# epoch and keeps the last figure when it gets none, so a failed fetch also
# waits out the TTL. The job runs in ~/.claude, a dir without project settings.
# ---------------------------------------------------------------------------
usage_cache="$HOME/.claude/.fable-usage-cache"
fable_pct=""
if [ -f "$usage_cache" ]; then
    read -r usage_ts fable_pct < "$usage_cache" 2>/dev/null
    case "$usage_ts" in ''|*[!0-9]*) usage_ts=0; fable_pct="" ;; esac
else
    usage_ts=0
fi
now=$(date +%s)
if [ $(( now - usage_ts )) -ge 300 ] && command -v claude >/dev/null 2>&1 && command -v timeout >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
    usage_lock="${usage_cache}.lock"
    [ -n "$(find "$usage_lock" -mmin +2 2>/dev/null)" ] && rm -f "$usage_lock"
    if [ ! -f "$usage_lock" ]; then
        touch "$usage_lock"
        (
            pct=$(cd "$HOME/.claude" && timeout 20 claude -p "/usage" \
                    --output-format stream-json --verbose --no-session-persistence \
                    --setting-sources project,local < /dev/null \
                  | jq -r 'select(.usage_report) | [.usage_report.rate_limits.limits[]? | select(.kind=="weekly_scoped" and .scope.model.display_name=="Fable") | .percent][0] // empty' 2>/dev/null)
            case "$pct" in ''|*[!0-9.]*) pct="$fable_pct" ;; esac
            printf '%s %s\n' "$(date +%s)" "$pct" > "$usage_cache"
            rm -f "$usage_lock"
        ) >/dev/null 2>&1 &
    fi
fi

# ---------------------------------------------------------------------------
# Context token count, colored by absolute size (per-turn cost proxy). Thresholds
# are a tunable heuristic: spend scales with absolute tokens (each turn re-bills
# ~the whole context), not the fraction of a 200k/1M window. NB: total_input
# includes cache reads (~0.1x price), so it overstates true spend at high cache %.
# ---------------------------------------------------------------------------
# The input token count from which the status line shows the fire alarm. The
# value is a visual marker only and stays until a new context range is set.
# The subagent rows mod holds the same value as FIRE_TOKENS in
# mods/subagent-rows/hooks/row.ts: change the two together.
fire_tokens=385000
if [ -n "$total_input" ] && [ "$total_input" -gt 0 ] 2>/dev/null; then
    tok_k=$(awk "BEGIN{printf \"%.1f\", $total_input/1000}")
    # thresholds: 100k cool / 200k warm / 300k hot / beyond: crit (fire at 385k)
    tok_color=$(temp_color "$total_input" 100000 200000 300000)
    tok_seg="$(printf "${tok_color}${tok_k}k${reset}")"

    # Fire alarm from fire_tokens input tokens.
    if [ "$total_input" -ge "$fire_tokens" ]; then
        tok_seg="🔥$(printf "${temp_fire}${tok_k}k${reset}")🔥"
    fi
fi

# ---------------------------------------------------------------------------
# line4 (emitted fourth): cache hit % | token count
#   Segments are built in their original sections above; here we relocate them
#   onto their own line, in order, omitting any that are empty.
# ---------------------------------------------------------------------------
line4=""
append_line4() {
    [ -n "$1" ] || return
    if [ -n "$line4" ]; then line4="${line4}${sep}$1"; else line4="$1"; fi
}
append_line4 "$cache_seg"
append_line4 "$tok_seg"

# ---------------------------------------------------------------------------
# Bar widths: the 5h usage bar and the line-5 balance gauge each scale so
# their line ends flush with the longest line, floored at $bar_min (the target
# width accounts for each bar's own minimum footprint). Visible widths need
# ANSI/OSC-8 stripping and wcwidth (emoji are 2 columns), so they are computed
# in python3; without python3 both bars stay at $bar_min.
# ---------------------------------------------------------------------------
bar_min=20
bar_width=$bar_min
gauge_width=$bar_min
# overhead around bar content: usage bar = space + brackets; gauge line = brackets only
bar_ov=3
gauge_ov=2
if command -v python3 >/dev/null 2>&1; then
    widths=$(printf '%s\n%s\n%s\n%s' "$line1" "$line2" "$line3" "$line4" | python3 -c '
import sys, re, unicodedata
ansi = re.compile("\x1b\\]8;;[^\x07]*\x07|\x1b\\[[0-9;]*m")
def w(s):
    s = ansi.sub("", s)
    return sum(0 if unicodedata.combining(c)
               else 2 if unicodedata.east_asian_width(c) in "WF"
               else 1 for c in s)
lines = sys.stdin.read().split("\n")
while len(lines) < 4: lines.append("")
print(*(w(l) for l in lines[:4]))
' 2>/dev/null)
    set -- $widths
    if [ $# -eq 4 ]; then
        w1=$1; w2=$2; w3=$3; p4=$4
        target=$w1
        [ "$w2" -gt "$target" ] && target=$w2
        [ "$w3" -gt "$target" ] && target=$w3
        m4=$(( p4 + bar_ov + bar_min ));  [ "$m4" -gt "$target" ] && target=$m4
        m5=$(( gauge_ov + bar_min ));     [ "$m5" -gt "$target" ] && target=$m5
        bar_width=$(( target - p4 - bar_ov ))
        gauge_width=$(( target - gauge_ov ))
    fi
fi

# 5h usage bar (appended to line4): pct left-anchored, time-to-reset
# right-anchored inside the bar; label chars render reverse-video where
# they cross the filled region. An account without a 5-hour limit gets a
# [∞] in place of the bar.

if [ -n "$rate_5h" ]; then
    rate_int=$(printf '%.0f' "$rate_5h")

    # Bar color grades the budget consumed: 49 / 69 / 84
    bar_color=$(temp_color "$rate_int" 49 69 84)

    # Time-to-reset countdown, e.g. "1h59m", colored by inverse temperature:
    # long wait until budget refill = crit, nearly there = cool (hour bands).
    reset_str=""
    time_color="$normal_white"
    remain=$(reset_remaining "$rate_5h_reset")
    if [ -n "$remain" ]; then
        reset_str=$(reset_countdown "$remain")
        time_color=$(temp_color "$remain" 3599 7199 10799)
    fi

    filled=$(( rate_int * bar_width / 100 ))
    [ "$filled" -gt "$bar_width" ] && filled=$bar_width
    label_l="${rate_int}%"
    label_r="$reset_str"
    pos_l=0
    pos_r=$(( bar_width - ${#label_r} ))

    bar=""
    i=0
    while [ "$i" -lt "$bar_width" ]; do
        ch=""
        ch_color=""
        li=$(( i - pos_l ))
        ri=$(( i - pos_r ))
        if [ "$li" -ge 0 ] && [ "$li" -lt "${#label_l}" ]; then
            ch="${label_l:$li:1}"
            ch_color="$bar_color"
        elif [ -n "$label_r" ] && [ "$ri" -ge 0 ] && [ "$ri" -lt "${#label_r}" ]; then
            ch="${label_r:$ri:1}"
            ch_color="$time_color"
        fi
        if [ -n "$ch" ]; then
            if [ "$i" -lt "$filled" ]; then
                bar="${bar}$(printf "${ch_color}\033[7m%s\033[27m${reset}" "$ch")"
            else
                bar="${bar}$(printf "${ch_color}%s${reset}" "$ch")"
            fi
        elif [ "$i" -lt "$filled" ]; then
            bar="${bar}$(printf "${bar_color}█${reset}")"
        else
            bar="${bar}$(printf "${normal_white}·${reset}")"
        fi
        i=$(( i + 1 ))
    done
    line4="${line4}$(printf " ${normal_white}[${reset}%s${normal_white}]${reset}" "$bar")"
elif jq -e '(.cachedUsageUtilization.utilization.limits // [])
        | length > 0 and all(.[]; .kind != "session")' \
        "$HOME/.claude.json" >/dev/null 2>&1; then
    # Claude Code saves the limits of the account in ~/.claude.json. The
    # 5-hour limit has the kind "session". The payload cannot show a
    # missing limit, because Claude Code also drops five_hour when a
    # 5-hour window ends.
    line4="${line4}$(printf " ${normal_white}[${reset}${bold_green}∞${reset}${normal_white}]${reset}")"
else
    # No 5h data yet, or no usage list (not a Pro/Max session) — "?" bar
    # ("? " adds 2 visible chars inside the brackets, so shorten the bar to match)
    qbar_width=$(( bar_width - 2 ))
    [ "$qbar_width" -lt 1 ] && qbar_width=1
    bar_empty=""
    i=0
    while [ "$i" -lt "$qbar_width" ]; do
        bar_empty="${bar_empty}·"
        i=$(( i + 1 ))
    done
    line4="${line4}$(printf " ${normal_white}[? ${bar_empty}]${reset}")"
fi

# ---------------------------------------------------------------------------
# Line 5: weekly usage gauge — absolute quota utilization, filling outward
# from the center divider. Left (light blue): Fable's weekly limit %. Right
# (pink): all-models weekly limit % (payload seven_day). The Fable side comes
# from the usage-endpoint cache above (metered, same number /usage shows).
# Balance shows itself as the sides fill at different rates — equal lengths =
# Fable on target. The weekly time-to-reset is right-anchored inside the gauge,
# as the 5h bar anchors its own countdown.
# ---------------------------------------------------------------------------
gauge=""
if [ -n "$fable_pct" ] && [ -n "$rate_7d" ]; then
    usable=$(( gauge_width - 1 ))
    left_cap=$(( usable / 2 ))
    right_cap=$(( usable - left_cap ))
    all_int=$(printf '%.0f' "$rate_7d")
    fable_int=$(printf '%.0f' "$fable_pct")
    [ "$all_int" -gt 100 ] && all_int=100
    [ "$fable_int" -gt 100 ] && fable_int=100
    left_fill=$(( (fable_int * left_cap + 50) / 100 ))
    right_fill=$(( (all_int * right_cap + 50) / 100 ))

    # Countdown to the weekly reset. Day bands grade it as the 5h bar's hour
    # bands do: long wait until refill = crit, nearly there = cool.
    week_str=""
    week_color="$normal_white"
    remain=$(reset_remaining "$rate_7d_reset")
    if [ -n "$remain" ]; then
        week_str=$(reset_countdown "$remain")
        week_color=$(temp_color "$remain" 86399 172799 259199)
    fi
    week_pos=$(( right_cap - ${#week_str} ))

    i=0
    while [ "$i" -lt "$left_cap" ]; do
        if [ "$i" -lt $(( left_cap - left_fill )) ]; then
            gauge="${gauge}$(printf "${normal_white}·${reset}")"
        else
            gauge="${gauge}$(printf "${gauge_fable}█${reset}")"
        fi
        i=$(( i + 1 ))
    done
    gauge="${gauge}$(printf "${normal_white}│${reset}")"
    i=0
    while [ "$i" -lt "$right_cap" ]; do
        wi=$(( i - week_pos ))
        if [ -n "$week_str" ] && [ "$wi" -ge 0 ] && [ "$wi" -lt "${#week_str}" ]; then
            ch="${week_str:$wi:1}"
            if [ "$i" -lt "$right_fill" ]; then
                gauge="${gauge}$(printf "${week_color}\033[7m%s\033[27m${reset}" "$ch")"
            else
                gauge="${gauge}$(printf "${week_color}%s${reset}" "$ch")"
            fi
        elif [ "$i" -lt "$right_fill" ]; then
            gauge="${gauge}$(printf "${gauge_other}█${reset}")"
        else
            gauge="${gauge}$(printf "${normal_white}·${reset}")"
        fi
        i=$(( i + 1 ))
    done
else
    # No figure — the first render before the fetch finishes, or an account that
    # never gets one (no Fable weekly row, or no seven_day) — "?" placeholder
    usable=$(( gauge_width - 3 ))
    [ "$usable" -lt 1 ] && usable=1
    left_cap=$(( usable / 2 ))
    right_cap=$(( usable - left_cap ))
    gauge="? "
    i=0
    while [ "$i" -lt "$left_cap" ]; do gauge="${gauge}·"; i=$(( i + 1 )); done
    gauge="${gauge}│"
    i=0
    while [ "$i" -lt "$right_cap" ]; do gauge="${gauge}·"; i=$(( i + 1 )); done
    gauge="$(printf "${normal_white}%s${reset}" "$gauge")"
fi
line5="$(printf "${normal_white}[${reset}%s${normal_white}]${reset}" "$gauge")"

# ---------------------------------------------------------------------------
# Right-side figure: an animated ASCII critter drawn flush-right across the
# rows. All art + animation + alignment lives in statusline-critter.py; here we
# only feed it the left content and the render width.
#
# Width: Claude Code sets COLUMNS to the terminal width before every render,
# so the figure tracks window resizes. tput cannot read the width because
# Claude Code captures the output. Fallback: 80. The right margin keeps the
# figure clear of the columns the TUI reserves.
# ---------------------------------------------------------------------------
term_w="${COLUMNS:-80}"
case "$term_w" in ''|*[!0-9]*) term_w=80 ;; esac
right_margin=4
eff_w=$(( term_w > right_margin ? term_w - right_margin : term_w ))

critter_script="$HOME/.claude/statusline-critter.py"
# Active critter: name in ~/.claude/.statusline-critter (env vars don't reach
# this subprocess), default "cat". Switch with: echo snake > ~/.claude/.statusline-critter
critter_name="cat"
critter_cfg="$HOME/.claude/.statusline-critter"
[ -f "$critter_cfg" ] && critter_name=$(tr -d '[:space:]' < "$critter_cfg" 2>/dev/null)
[ -z "$critter_name" ] && critter_name="cat"
if command -v python3 >/dev/null 2>&1 && [ -f "$critter_script" ]; then
    printf '%s\n%s\n%s\n%s\n%s\n' "$line1" "$line2" "$line3" "$line4" "$line5" \
        | python3 "$critter_script" --width "$eff_w" --critter "$critter_name" \
            --session "$session_id"
else
    # Fallback: no python3 / no critter script — emit left lines only, skip empties.
    output=""
    for l in "$line1" "$line2" "$line3" "$line4" "$line5"; do
        [ -n "$l" ] && { [ -n "$output" ] && output="${output}\n${l}" || output="${l}"; }
    done
    printf "%b" "$output"
fi
