# shellcheck shell=bash
# Bus factor: the fewest authors whose combined lines reach the threshold.

# Reads "lines<TAB>author" (sorted, biggest first) on stdin.
# Prints "factor<TAB>authors<TAB>total" then "lines<TAB>pct<TAB>cumpct<TAB>author" rows.
bf_rank_awk() {
  awk -F'\t' -v t="$BF_THRESHOLD" '
    { n++; l[n] = $1; a[n] = $2; total += $1 }
    END {
      if (n == 0) { printf "0\t0\t0\n"; exit }
      cum = 0; factor = 0
      for (i = 1; i <= n; i++) {
        cum += l[i]
        if (!factor && cum * 100 >= t * total) factor = i
      }
      printf "%d\t%d\t%d\n", factor, n, total
      cum = 0
      for (i = 1; i <= n; i++) {
        cum += l[i]
        printf "%d\t%.1f\t%.1f\t%s\n", l[i], l[i] * 100 / total, cum * 100 / total, a[i]
      }
    }
  '
}

# Uses the Rust ranker when it is built or on PATH, otherwise awk.
bf_rank() {
  local bin=""
  if [ -x "$BF_ROOT/rust/target/release/bf-rank" ]; then
    bin="$BF_ROOT/rust/target/release/bf-rank"
  elif command -v bf-rank >/dev/null 2>&1; then
    bin="$(command -v bf-rank)"
  fi
  if [ -n "$bin" ] && [ -z "${BF_NO_RUST:-}" ]; then
    "$bin" "$BF_THRESHOLD"
  else
    bf_rank_awk
  fi
}
