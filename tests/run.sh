#!/usr/bin/env bash
# Builds throwaway git repos with known authors and checks busfactor's output.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BF="$ROOT/bin/busfactor"
pass=0; fail=0
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

commit_as() { # repo author file lines
  local repo="$1" author="$2" file="$3" n="$4"
  seq 1 "$n" >>"$repo/$file"
  git -C "$repo" add "$file"
  git -C "$repo" -c user.name="$author" -c user.email="$author@example.com" commit -qm "$author edits $file"
}

check() { # name expected actual
  if [ "$2" = "$3" ]; then pass=$((pass + 1)); echo "ok   $1"
  else fail=$((fail + 1)); echo "FAIL $1: expected [$2], got [$3]"; fi
}

repo="$work/repo"; git init -q "$repo"
commit_as "$repo" alice a.txt 60
commit_as "$repo" bob b.txt 30
commit_as "$repo" carol c.txt 10
commit_as "$repo" bob a.txt 5

json="$(NO_COLOR=1 "$BF" -C "$repo" -j)"
check "json bus factor at 50%" '"bus_factor":1' "$(grep -o '"bus_factor":[0-9]*' <<<"$json")"
check "json author count" '"authors":3' "$(grep -o '"authors":[0-9]*' <<<"$json")"
check "json total lines" '"lines":105' "$(grep -o '"lines":[0-9]*,' <<<"$json" | head -1 | tr -d ,)"

check "threshold 95 needs all three" "3" \
  "$("$BF" -C "$repo" -j -t 95 | grep -o '"bus_factor":[0-9]*' | cut -d: -f2)"

check "table headline" "busfactor: 1  (1 of 3 authors own 50%+ of the code)" \
  "$(NO_COLOR=1 "$BF" -C "$repo" 2>/dev/null | head -1)"

check "lonely files exclude shared a.txt" "b.txt c.txt" \
  "$(NO_COLOR=1 "$BF" -C "$repo" -f | awk '/^  [a-z]\.txt/ {print $1}' | sort | xargs)"

check "--path limits history" '"authors":1' \
  "$("$BF" -C "$repo" -j -p c.txt | grep -o '"authors":[0-9]*')"

empty="$work/empty"; git init -q "$empty" 2>/dev/null
check "empty repo" "busfactor: no history found" "$(NO_COLOR=1 "$BF" -C "$empty")"

check "bad threshold fails" "1" "$("$BF" -C "$repo" -t 0 >/dev/null 2>&1; echo $?)"
check "not a repo fails" "1" "$("$BF" -C "$work" >/dev/null 2>&1; echo $?)"

rank_in="$(printf '60\talice\n35\tbob\n10\tcarol\n')"
awk_out="$(BF_THRESHOLD=50 bash -c ". '$ROOT/lib/factor.sh'; bf_rank_awk" <<<"$rank_in")"
if [ -x "$ROOT/rust/target/release/bf-rank" ]; then
  check "rust ranker matches awk" "$awk_out" "$("$ROOT/rust/target/release/bf-rank" 50 <<<"$rank_in")"
else
  echo "skip rust ranker (run 'make rust' to build it)"
fi

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
