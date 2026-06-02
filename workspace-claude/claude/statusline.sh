#!/usr/bin/env bash

RESET=$'\033[0m'
CYAN=$'\033[36m'

INPUT=$(cat)

# Single jq call: all fields parsed at once
mapfile -t F < <(echo "$INPUT" | jq -r '
  .model.display_name // "unknown",
  (.worktree.branch // "-"),
  (.context_window.used_percentage // "?"),
  (.rate_limits.five_hour.used_percentage // "null"),
  (.rate_limits.five_hour.resets_at // "null"),
  (.rate_limits.seven_day.used_percentage // "null"),
  (.rate_limits.seven_day.resets_at // "null")
')

MODEL="${F[0]}" 
WB="${F[1]}" 
CTX_UP="${F[2]}"
FIVEH_UP="${F[3]}" 
FIVEH_R="${F[4]}" 
SEVEND_UP="${F[5]}" 
SEVEND_R="${F[6]}"

# Converts Unix epoch to a readable datetime, or "-" if absent
fmt_epoch() {
  local epoch="$1"
  [[ "$epoch" == "null" || -z "$epoch" ]] && { echo "-"; return; }
  date -d "@${epoch}" "+%d/%m %H:%M"
}

# Formats a rate limit field as "XX% (reset: DD/MM HH:MM)", or "n/a" if absent
fmt_rate() {
  local pct="$1" epoch="$2"
  [[ "$pct" == "null" ]] && { echo "n/a"; return; }
  echo "${pct}% (reset: $(fmt_epoch "$epoch"))"
}

printf "${CYAN}model:${RESET}[%s] | ${CYAN}branch:${RESET}[%s] | ${CYAN}ctx:${RESET}[%s%%] | ${CYAN}rate_5h:${RESET}[%s] | ${CYAN}rate_7d:${RESET}[%s]\n" \
  "$MODEL" "$WB" "$CTX_UP" \
  "$(fmt_rate "$FIVEH_UP" "$FIVEH_R")" \
  "$(fmt_rate "$SEVEND_UP" "$SEVEND_R")"
