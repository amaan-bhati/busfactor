#!/usr/bin/env bash
# Installs busfactor into PREFIX (default ~/.local) by linking bin/busfactor.
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
ROOT="$(cd "$(dirname "$0")" && pwd)"

mkdir -p "$PREFIX/bin"
ln -sf "$ROOT/bin/busfactor" "$PREFIX/bin/busfactor"

if command -v cargo >/dev/null 2>&1; then
  echo "building bf-rank (Rust) ..."
  cargo build --release --quiet --manifest-path "$ROOT/rust/Cargo.toml"
else
  echo "cargo not found: using the awk ranker (same results)"
fi

echo "installed: $PREFIX/bin/busfactor"
case ":$PATH:" in *":$PREFIX/bin:"*) ;; *) echo "add $PREFIX/bin to your PATH" ;; esac
