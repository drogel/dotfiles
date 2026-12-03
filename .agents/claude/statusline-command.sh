#!/usr/bin/env bash

# Claude Code status line — model name, context usage, and account rate limits

input=$(cat)
model=$(echo "$input" | jq -r '.model.display_name')
effort=$(echo "$input" | jq -r '.effort.level // empty')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

# Expose the limits to agents, which cannot read the status line (e.g. scheduled prompts that check usage)
if [ -n "$week_pct" ]; then
    echo "$input" | jq -c '{seven_day: .rate_limits.seven_day.used_percentage, five_hour: .rate_limits.five_hour.used_percentage, updated_at: now}' \
        > "$HOME/.claude/state/rate-limits.json.tmp" && mv "$HOME/.claude/state/rate-limits.json.tmp" "$HOME/.claude/state/rate-limits.json"
fi

# Colors (ANSI escape codes, compatible with printf)
bold="\e[1m"
reset="\e[0m"
white="\e[38;5;251m"
cyan="\e[38;5;37m"

# Context usage indicator (single %)
ctx_part=""
if [ -n "$used" ]; then
    ctx_part=" | ctx: $(printf '%.0f' "$used")%"
fi

# Account rate limits (only shown when data is available)
limits_part=""
if [ -n "$five_pct" ] || [ -n "$week_pct" ]; then
    limits_inner=""
    if [ -n "$five_pct" ]; then
        limits_inner="5h:$(printf '%.0f' "$five_pct")%"
    fi
    if [ -n "$week_pct" ]; then
        [ -n "$limits_inner" ] && limits_inner="$limits_inner "
        limits_inner="${limits_inner}7d:$(printf '%.0f' "$week_pct")%"
    fi
    limits_part=" | $limits_inner"
fi

# Prefix: folder and branch [flags], colors from the .bash_prompt dotfile
purple="\e[38;5;125m"
yellow="\e[38;5;136m"

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
[ -z "$cwd" ] && cwd=$(pwd)
display_cwd="${cwd/#"$HOME"/\~}"

git_part=""
if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --quiet --short HEAD 2>/dev/null \
        || git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null \
        || echo "(unknown)")
    flags=""
    porcelain=$(git -C "$cwd" --no-optional-locks status --porcelain --ignore-submodules 2>/dev/null)
    echo "$porcelain" | grep -q '^[MADRC]' && flags="${flags}+"
    echo "$porcelain" | grep -q '^.[MD]' && flags="${flags}!"
    echo "$porcelain" | grep -q '^??' && flags="${flags}?"
    git -C "$cwd" --no-optional-locks rev-parse --verify refs/stash >/dev/null 2>&1 && flags="${flags}\$"
    [ -n "$flags" ] && flags=" [${flags}]"
    git_part=$(printf "${white} on ${purple}%s${yellow}%s" "$branch" "$flags")
fi

effort_part=""
[ -n "$effort" ] && effort_part=" ${effort}"

printf "${cyan}%s%s${white} | ${bold}${cyan}%s${reset}${white}%s%s${reset}" \
    "$display_cwd" \
    "$git_part" \
    "$model" \
    "$effort_part" \
    "${ctx_part}${limits_part}"
