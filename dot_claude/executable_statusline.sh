#!/usr/bin/env bash
set -eo pipefail

# ╔══════════════════════════════════════════════╗
# ║  Claude Code Statusline — Gruvbox Powerline  ║
# ║  Color flow matches starship.toml exactly     ║
# ║  Empty segments are auto-hidden               ║
# ╚══════════════════════════════════════════════╝

input=$(cat)

# ── Gruvbox Dark palette (24-bit true color) ──
RST=$'\033[0m'
BOLD=$'\033[1m'
DIM=$'\033[2m'
FG0=$'\033[38;2;251;241;199m'         # #fbf1c7

BG_MAG=$'\033[48;2;177;98;134m'       # #b16286
BG_ORA=$'\033[48;2;214;93;14m'        # #d65d0e
BG_YEL=$'\033[48;2;215;153;33m'       # #d79921
BG_AQU=$'\033[48;2;104;157;106m'      # #689d6a
BG_BLU=$'\033[48;2;69;133;136m'       # #458588
BG_RED=$'\033[48;2;204;36;29m'        # #cc241d
BG_GRN=$'\033[48;2;152;151;26m'       # #98971a
BG_BG3=$'\033[48;2;102;92;84m'        # #665c54
BG_BG2=$'\033[48;2;80;73;69m'         # #504945

FG_MAG=$'\033[38;2;177;98;134m'
FG_ORA=$'\033[38;2;214;93;14m'
FG_YEL=$'\033[38;2;215;153;33m'
FG_AQU=$'\033[38;2;104;157;106m'
FG_BLU=$'\033[38;2;69;133;136m'
FG_RED=$'\033[38;2;204;36;29m'
FG_GRN=$'\033[38;2;152;151;26m'
FG_BG3=$'\033[38;2;102;92;84m'
FG_BG2=$'\033[38;2;80;73;69m'

SEP=''  # U+E0B0 Powerline right arrow

# ── Parse JSON (individual jq calls for reliability) ──
j() { echo "$input" | jq -r "$1 // \"$2\"" 2>/dev/null || echo "$2"; }

MODEL=$(j '.model.display_name' 'Claude')
PROJECT_DIR=$(j '.workspace.project_dir' '')
CWD=$(j '.workspace.current_dir' '')
CTX_PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0 | floor' 2>/dev/null || echo 0)
COST=$(j '.cost.total_cost_usd' '0')
DUR_MS=$(j '.cost.total_duration_ms' '0')
LINES_ADD=$(j '.cost.total_lines_added' '0')
LINES_DEL=$(j '.cost.total_lines_removed' '0')
AGENT=$(j '.agent.name' '')
WORKTREE=$(j '.worktree.name' '')
RATE_5H=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // -1' 2>/dev/null || echo -1)
RATE_5H_RESET=$(j '.rate_limits.five_hour.resets_at' '0')
IN_TOKENS=$(j '.context_window.total_input_tokens' '0')
OUT_TOKENS=$(j '.context_window.total_output_tokens' '0')
CACHE_TOKENS=$(j '.context_window.current_usage.cache_read_input_tokens' '0')
OUT_STYLE=$(j '.output_style.name' '')
API_DUR_MS=$(j '.cost.total_api_duration_ms' '0')

# Project name (basename)
PROJECT="${PROJECT_DIR##*/}"
: "${PROJECT:=${CWD##*/}}"

# ── Derived values ────────────────────────────
COST_FMT=$(printf '%.2f' "$COST")

DUR_SEC=$(( DUR_MS / 1000 ))
if (( DUR_SEC >= 3600 )); then
  DUR_FMT="$((DUR_SEC / 3600))h$((DUR_SEC % 3600 / 60))m"
elif (( DUR_SEC >= 60 )); then
  DUR_FMT="$((DUR_SEC / 60))m$((DUR_SEC % 60))s"
else
  DUR_FMT="${DUR_SEC}s"
fi

API_DUR_SEC=$(( API_DUR_MS / 1000 ))
if (( API_DUR_SEC >= 60 )); then
  API_DUR_FMT="$((API_DUR_SEC / 60))m$((API_DUR_SEC % 60))s"
else
  API_DUR_FMT="${API_DUR_SEC}s"
fi

# Format token counts (K/M)
fmt_tokens() {
  local n=$1
  if (( n >= 1000000 )); then
    printf '%.1fM' "$(echo "scale=1; $n/1000000" | bc)"
  elif (( n >= 1000 )); then
    printf '%.1fK' "$(echo "scale=1; $n/1000" | bc)"
  else
    echo "$n"
  fi
}
IN_FMT=$(fmt_tokens "$IN_TOKENS")
OUT_FMT=$(fmt_tokens "$OUT_TOKENS")
CACHE_FMT=$(fmt_tokens "$CACHE_TOKENS")

# Context bar — 10 chars
(( CTX_PCT > 100 )) && CTX_PCT=100
FILLED=$((CTX_PCT / 10))
EMPTY=$((10 - FILLED))
BAR=""
(( FILLED > 0 )) && BAR+=$(printf "%${FILLED}s" | tr ' ' '█')
(( EMPTY  > 0 )) && BAR+=$(printf "%${EMPTY}s"  | tr ' ' '░')

# Rate limit reset countdown
RATE_RESET_FMT=""
if (( RATE_5H_RESET > 0 )); then
  NOW=$(date +%s)
  DIFF=$(( RATE_5H_RESET - NOW ))
  if (( DIFF > 0 )); then
    RATE_RESET_FMT=" $((DIFF/3600))h$((DIFF%3600/60))m"
  fi
fi

# Git branch
GIT_BR=""
if [ -n "$CWD" ]; then
  GIT_BR=$(git -C "$CWD" branch --show-current 2>/dev/null) || true
fi

# ── Dynamic Powerline builder ────────────────
out=""
PREV_FG=""

emit() {
  local bg="$1" fg="$2" content="$3"
  if [ -n "$PREV_FG" ]; then
    out+="${PREV_FG}${bg}${SEP}${RST}"
  fi
  out+="${bg}${FG0}${content}${RST}"
  PREV_FG="$fg"
}

end_bar() {
  [ -n "$PREV_FG" ] && out+="${PREV_FG}${SEP}${RST}"
}

# ── Compute visible width of a segment (strip ANSI) ──
strip_ansi() { printf '%s' "$1" | sed $'s/\033\[[0-9;]*m//g'; }

# ── Emit segments (skip empty ones) ──────────

# Collect all segments as (bg fg content) tuples
SEGS=()
seg() { SEGS+=("$1|$2|$3"); }

# Model + output style (magenta)
if [ -n "$OUT_STYLE" ] && [ "$OUT_STYLE" != "default" ]; then
  FG_DIM=$'\033[38;2;220;210;190m'
  seg "$BG_MAG" "$FG_MAG" "${BOLD} 󰚩 ${MODEL} ${RST}${BG_MAG}${FG_DIM}${OUT_STYLE} "
else
  seg "$BG_MAG" "$FG_MAG" "${BOLD} 󰚩 ${MODEL} "
fi

# Project (orange)
seg "$BG_ORA" "$FG_ORA" " ${PROJECT} "

# Context % (yellow)
seg "$BG_YEL" "$FG_YEL" " ${BAR} ${CTX_PCT}% "

# Rate limits (red if >80%, green if available)
RATE_5H_INT=${RATE_5H%.*}
if (( RATE_5H_INT >= 0 )); then
  if (( RATE_5H_INT >= 80 )); then
    seg "$BG_RED" "$FG_RED" " 󰓅 ${RATE_5H_INT}%${RATE_RESET_FMT} "
  else
    seg "$BG_GRN" "$FG_GRN" " 󰓅 ${RATE_5H_INT}% "
  fi
fi

# Tokens: in / out / cache (aqua)
if (( IN_TOKENS > 0 || OUT_TOKENS > 0 )); then
  TOK_SEG=" 󰘍 ${IN_FMT}↑${OUT_FMT}"
  (( CACHE_TOKENS > 0 )) && TOK_SEG+=" 󰅒 ${CACHE_FMT}"
  seg "$BG_AQU" "$FG_AQU" "${TOK_SEG} "
fi

# Cost (blue)
if [ "$COST_FMT" != "0.00" ]; then
  seg "$BG_BLU" "$FG_BLU" "  \$${COST_FMT} "
fi

# Duration: total + API wait (bg3)
if (( DUR_SEC > 0 )); then
  DUR_SEG="  ${DUR_FMT}"
  (( API_DUR_SEC > 0 )) && DUR_SEG+=" 󱎫 ${API_DUR_FMT}"
  seg "$BG_BG3" "$FG_BG3" "${DUR_SEG} "
fi

# Lines / Git / Agent (bg2)
TAIL=""
if (( LINES_ADD > 0 || LINES_DEL > 0 )); then
  TAIL=" +${LINES_ADD}/-${LINES_DEL}"
fi
if [ -n "$AGENT" ]; then
  TAIL+="  ${AGENT}"
elif [ -n "$WORKTREE" ]; then
  TAIL+="  ${WORKTREE}"
elif [ -n "$GIT_BR" ]; then
  TAIL+="  ${GIT_BR}"
fi
if [ -n "$TAIL" ]; then
  seg "$BG_BG2" "$FG_BG2" "${TAIL} "
fi

# ── Measure total width and decide layout ─────
TERM_W="${COLUMNS:-$(tput cols 2>/dev/null || echo 120)}"
TOTAL_W=0
for s in "${SEGS[@]}"; do
  content="${s#*|*|}"
  # Rough visible width: strip escape codes
  vis=$(strip_ansi "$content")
  TOTAL_W=$(( TOTAL_W + ${#vis} + 1 ))  # +1 for separator
done

if (( TOTAL_W <= TERM_W )); then
  # Single line — fits
  for s in "${SEGS[@]}"; do
    IFS='|' read -r bg fg content <<< "$s"
    emit "$bg" "$fg" "$content"
  done
  end_bar
  printf '%s' "$out"
else
  # Two lines — split at midpoint
  MID=$(( ${#SEGS[@]} / 2 ))
  # Try to split after rate limits / before tokens
  for i in "${!SEGS[@]}"; do
    content="${SEGS[$i]#*|*|}"
    if [[ "$content" == *"󰘍"* ]]; then
      MID=$i; break
    fi
  done

  # Line 1
  for (( i=0; i<MID; i++ )); do
    IFS='|' read -r bg fg content <<< "${SEGS[$i]}"
    emit "$bg" "$fg" "$content"
  done
  end_bar
  printf '%s\n' "$out"

  # Line 2
  out=""
  PREV_FG=""
  for (( i=MID; i<${#SEGS[@]}; i++ )); do
    IFS='|' read -r bg fg content <<< "${SEGS[$i]}"
    emit "$bg" "$fg" "$content"
  done
  end_bar
  printf '%s' "$out"
fi
