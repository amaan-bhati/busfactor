# shellcheck shell=bash
# Files at risk: files that still exist and only one person has ever changed.

# Prints "lines<TAB>author<TAB>file", biggest first.
bf_lonely_files() {
  local tracked
  tracked="$(mktemp)"
  if [ -n "$BF_PATH" ]; then
    git -C "$BF_REPO" ls-files -- "$BF_PATH" >"$tracked"
  else
    git -C "$BF_REPO" ls-files >"$tracked"
  fi
  bf_history | awk -F'\t' -v tracked="$tracked" '
    BEGIN { while ((getline f < tracked) > 0) live[f] = 1 }
    /^@/ { author = substr($0, 2); next }
    NF == 3 && $1 ~ /^[0-9]+$/ && ($3 in live) {
      lines[$3] += $1 + $2
      if (!($3 SUBSEP author in seen)) { seen[$3, author] = 1; count[$3]++; owner[$3] = author }
    }
    END { for (f in count) if (count[f] == 1) printf "%d\t%s\t%s\n", lines[f], owner[f], f }
  ' | sort -t$'\t' -k1,1nr -k3,3
  rm -f "$tracked"
}

bf_report_files() {
  local lines author file i=0 total
  total=$(bf_lonely_files | tee "$BF_TMP.files" | wc -l | tr -d ' ')
  printf '\n%sFiles only one person has touched: %s%s\n\n' "$BF_BOLD" "$total" "$BF_RESET"
  while IFS=$'\t' read -r lines author file; do
    i=$((i + 1))
    [ "$i" -gt "$BF_TOP" ] && break
    printf '  %-48.48s %s%-20.20s%s %7s lines\n' "$file" "$BF_DIM" "$author" "$BF_RESET" "$lines"
  done <"$BF_TMP.files"
  [ "$total" -gt "$BF_TOP" ] && printf '  %s... %s more%s\n' "$BF_DIM" "$((total - BF_TOP))" "$BF_RESET"
  rm -f "$BF_TMP.files"
  return 0
}
