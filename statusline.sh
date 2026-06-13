#!/bin/bash
# Claude Code status line — two-line layout
# Line 1: model | project | branch
# Line 2: context bar | used/max tokens (pct) | duration
input=$(cat)

# ---- Extract fields ----
MODEL=$(echo "$input" | jq -r '.model.display_name // "?"')
# DIR = actual cwd (used for git, so a worktree reports its own branch)
DIR=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
# PROJECT = the stable project root. In a worktree, project_dir points at the
# worktree leaf (<project>/.claude/worktrees/<name>), so strip that suffix to
# recover the real project — the 📁 badge then keeps showing the project name.
PROJECT=$(echo "$input" | jq -r '.workspace.project_dir // .workspace.current_dir // .cwd // ""')
PROJECT="${PROJECT%/.claude/worktrees/*}"

USED=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
MAX=$(echo "$input" | jq -r '.context_window.context_window_size // 200000')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)

DURATION_MS=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')

# Worktree name — provided by Claude Code, absent in the main working tree
WORKTREE=$(echo "$input" | jq -r '.workspace.git_worktree // empty')

# Reasoning effort, custom session name, agent name — all absent when unset
EFFORT=$(echo "$input" | jq -r '.effort.level // empty')
SESSION_NAME=$(echo "$input" | jq -r '.session_name // empty')
AGENT=$(echo "$input" | jq -r '.agent.name // empty')

# Extra directories added via /add-dir — basenames, comma-separated; empty if none
ADDED_DIRS=$(echo "$input" | jq -r '(.workspace.added_dirs // []) | map(. | sub(".*/";"")) | join(", ")')

# ---- Colors ----
CYAN='\033[36m'; DIM='\033[2m'; GREEN='\033[32m'; YELLOW='\033[33m'
RED='\033[31m'; BLUE='\033[34m'; MAGENTA='\033[35m'; BOLD='\033[1m'; RESET='\033[0m'

# ---- Format token counts as k (e.g. 117.9k) ----
fmt_k() { awk -v n="$1" 'BEGIN { printf "%.1fk", n/1000 }'; }
USED_FMT=$(fmt_k "$USED")
MAX_FMT=$(fmt_k "$MAX")

# ---- Context bar color by usage ----
if   [ "$PCT" -ge 90 ]; then BAR_COLOR="$RED"
elif [ "$PCT" -ge 70 ]; then BAR_COLOR="$YELLOW"
else BAR_COLOR="$GREEN"; fi

# ---- Build 12-char progress bar ----
BAR_WIDTH=12
FILLED=$((PCT * BAR_WIDTH / 100))
[ "$FILLED" -gt "$BAR_WIDTH" ] && FILLED=$BAR_WIDTH
EMPTY=$((BAR_WIDTH - FILLED))
BAR=""
[ "$FILLED" -gt 0 ] && printf -v F "%${FILLED}s" && BAR="${F// /█}"
[ "$EMPTY"  -gt 0 ] && printf -v E "%${EMPTY}s"  && BAR="${BAR}${E// /░}"

# ---- Git branch ----
GIT_SEG=""
if git -C "$DIR" rev-parse --git-dir > /dev/null 2>&1; then
    BRANCH=$(git -C "$DIR" branch --show-current 2>/dev/null)
    [ -z "$BRANCH" ] && BRANCH=$(git -C "$DIR" rev-parse --short HEAD 2>/dev/null)

    # Marker when inside a linked worktree (Claude Code sets this field)
    WT_SEG=""
    [ -n "$WORKTREE" ] && WT_SEG=" ${MAGENTA}🪵 ${WORKTREE}${RESET}"

    GIT_SEG=" ${DIM}|${RESET} ${BLUE}🌿 ${BRANCH}${RESET}${WT_SEG}"
fi

# ---- Duration ----
MINS=$((DURATION_MS / 60000))
SECS=$(((DURATION_MS % 60000) / 1000))

# ---- Optional line-1 badges (each hidden when its field is absent) ----
EFFORT_SEG=""
[ -n "$EFFORT" ]       && EFFORT_SEG=" ${MAGENTA}⚡${EFFORT}${RESET}"
SESSION_SEG=""
[ -n "$SESSION_NAME" ] && SESSION_SEG=" ${DIM}|${RESET} ${BOLD}🏷️ ${SESSION_NAME}${RESET}"
AGENT_SEG=""
[ -n "$AGENT" ]        && AGENT_SEG=" ${DIM}|${RESET} ${GREEN}🤖 ${AGENT}${RESET}"
ADDED_SEG=""
[ -n "$ADDED_DIRS" ]   && ADDED_SEG=" ${DIM}+${RESET}${CYAN}📂 ${ADDED_DIRS}${RESET}"

# ---- Output ----
printf '%b\n' "${CYAN}${MODEL}${RESET}${EFFORT_SEG}${AGENT_SEG}${SESSION_SEG} ${DIM}|${RESET} 📁 ${PROJECT##*/}${ADDED_SEG}${GIT_SEG}"
printf '%b\n' "${BAR_COLOR}${BAR}${RESET} ${USED_FMT}${DIM}/${RESET}${MAX_FMT} ${BAR_COLOR}(${PCT}%)${RESET} ${DIM}|${RESET} ⏱️ ${MINS}m ${SECS}s"
