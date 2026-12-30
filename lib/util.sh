# shellcheck shell=bash
# Small helpers shared by every busfactor module.

BF_VERSION="0.1.0"

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BF_BOLD=$'\033[1m'; BF_DIM=$'\033[2m'; BF_RED=$'\033[31m'
  BF_YELLOW=$'\033[33m'; BF_GREEN=$'\033[32m'; BF_RESET=$'\033[0m'
else
  BF_BOLD=""; BF_DIM=""; BF_RED=""; BF_YELLOW=""; BF_GREEN=""; BF_RESET=""
fi

bf_die() {
  printf 'busfactor: %s\n' "$*" >&2
  exit 1
}

bf_need() {
  command -v "$1" >/dev/null 2>&1 || bf_die "'$1' is required but not installed"
}
