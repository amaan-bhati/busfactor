# shellcheck shell=bash
# Output: a terminal table or JSON.

bf_json_escape() {
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'
}

bf_report_json() {
  local factor authors total rows="" sep="" lines pct cum author
  IFS=$'\t' read -r factor authors total <<<"$(head -n1 "$1")"
  while IFS=$'\t' read -r lines pct cum author; do
    rows+="$sep{\"author\":\"$(bf_json_escape "$author")\",\"lines\":$lines,\"share\":$pct}"
    sep=","
  done < <(tail -n +2 "$1")
  printf '{"bus_factor":%s,"authors":%s,"lines":%s,"threshold":%s,"owners":[%s]}\n' \
    "$factor" "$authors" "$total" "$BF_THRESHOLD" "$rows"
}

bf_report_table() {
  local factor authors total lines pct cum author i=0 color bar width
  IFS=$'\t' read -r factor authors total <<<"$(head -n1 "$1")"
  if [ "$authors" -eq 0 ]; then
    echo "busfactor: no history found"
    return 0
  fi

  if [ "$factor" -le 1 ]; then color="$BF_RED"
  elif [ "$factor" -le 3 ]; then color="$BF_YELLOW"
  else color="$BF_GREEN"; fi

  printf '%sbusfactor: %s%s%s  %s(%s of %s authors own %s%%+ of the code)%s\n\n' \
    "$BF_BOLD" "$color" "$factor" "$BF_RESET" "$BF_DIM" "$factor" "$authors" "$BF_THRESHOLD" "$BF_RESET"

  while IFS=$'\t' read -r lines pct cum author; do
    i=$((i + 1))
    [ "$i" -gt "$BF_TOP" ] && break
    width=$(awk -v p="$pct" 'BEGIN { printf "%d", p / 4 + 0.5 }')
    bar=$(printf '%*s' "$width" '' | tr ' ' '#')
    if [ "$i" -le "$factor" ]; then
      printf '  %s%2d. %-24.24s %6s%%  %-25s%s\n' "$color" "$i" "$author" "$pct" "$bar" "$BF_RESET"
    else
      printf '  %2d. %-24.24s %6s%%  %s\n' "$i" "$author" "$pct" "$bar"
    fi
  done < <(tail -n +2 "$1")

  [ "$authors" -gt "$BF_TOP" ] && printf '  %s... %s more%s\n' "$BF_DIM" "$((authors - BF_TOP))" "$BF_RESET"
  return 0
}

bf_main() {
  BF_TMP="$(mktemp)"
  trap 'rm -f "$BF_TMP"' EXIT
  bf_ownership | bf_rank >"$BF_TMP"
  if [ "$BF_JSON" -eq 1 ]; then
    bf_report_json "$BF_TMP"
  else
    bf_report_table "$BF_TMP"
    [ "$BF_FILES" -eq 1 ] && bf_report_files
  fi
  return 0
}
