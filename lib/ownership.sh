# shellcheck shell=bash
# Ownership: lines changed per author, from git history.
# Uses %aN so .mailmap merges duplicate identities.

# Prints raw "@author" / numstat lines for the selected history.
bf_history() {
  git -C "$BF_REPO" rev-parse --verify -q HEAD >/dev/null || return 0
  local args=(log --no-merges --no-renames --numstat --format='@%aN')
  [ -n "$BF_SINCE" ] && args+=(--since="$BF_SINCE")
  args+=(--)
  [ -n "$BF_PATH" ] && args+=("$BF_PATH")
  git -C "$BF_REPO" "${args[@]}"
}

# Prints "lines<TAB>author", biggest owner first.
bf_ownership() {
  bf_history | awk -F'\t' '
    /^@/ { author = substr($0, 2); next }
    NF == 3 && $1 ~ /^[0-9]+$/ { lines[author] += $1 + $2 }
    END { for (a in lines) if (lines[a] > 0) printf "%d\t%s\n", lines[a], a }
  ' | sort -t$'\t' -k1,1nr -k2,2
}

