# busfactor

How many people can your repo lose before nobody understands the code?

`busfactor` reads a repo's git history and tells you, right in the terminal. It is a plain shell CLI (bash + git + awk), with an optional Rust ranker.

```
$ busfactor
busfactor: 2  (2 of 12 authors own 50%+ of the code)

   1. Ada Lovelace               38.4%  ##########
   2. Grace Hopper               14.9%  ####
   3. Alan Turing                 9.2%  ##
  ... 9 more
```

## How it works

1. Counts lines changed (added + deleted) per author with `git log --numstat`, skipping merges. Author names go through `.mailmap`, so one person with two emails counts once.
2. Sorts authors by lines and finds the fewest whose combined share reaches the threshold (50% by default). That number is the bus factor.
3. With `--files`, lists files that still exist and only one person has ever changed.

## Install

```bash
git clone https://github.com/amaan-bhati/busfactor
cd busfactor
./install.sh          # links busfactor into ~/.local/bin (PREFIX=/usr/local to change)
```

`install.sh` also builds the Rust ranker (`bf-rank`) when `cargo` is available. Without it, busfactor uses awk and prints the same results.

## Usage

```bash
busfactor                         # current repo
busfactor -C ~/code/api           # another repo
busfactor --since "1 year ago"    # recent history only
busfactor --path src/payments     # one part of the codebase
busfactor -t 80                   # who owns 80% of the code?
busfactor --files                 # files only one person has touched
busfactor --json | jq .bus_factor # for scripts and CI
```

| Flag | Meaning |
|---|---|
| `-C <dir>` | Run on the repo at `<dir>` |
| `-s, --since <date>` | Only count history after `<date>` |
| `-p, --path <path>` | Only count changes under `<path>` |
| `-t, --threshold <n>` | Share the top authors must own, 1-100 (default 50) |
| `-n, --top <n>` | Rows to show (default 10) |
| `-f, --files` | List single-owner files |
| `-j, --json` | JSON output |

Colors: red for a bus factor of 1, yellow for 2-3, green above. Set `NO_COLOR=1` to turn them off.

## Development

```bash
make test    # throwaway git repos with known authors
make rust    # build rust/target/release/bf-rank
make lint    # shellcheck
```

## Layout

```
bin/busfactor     entrypoint and flags
lib/ownership.sh  lines per author from git log
lib/factor.sh     bus factor math (Rust ranker or awk)
lib/files.sh      single-owner files
lib/report.sh     table and JSON output
rust/             bf-rank, the optional Rust ranker
tests/run.sh      end-to-end tests
```

## License

MIT
