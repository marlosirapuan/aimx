#!/usr/bin/env bash
# aimx installer — symlinks the binary onto your PATH.
# Safe to re-run (idempotent). macOS and Linux.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"

GREEN=$'\033[32m'; YELLOW=$'\033[33m'; DIM=$'\033[2m'; RESET=$'\033[0m'
say() { printf '%s%s%s\n' "$GREEN" "$1" "$RESET"; }
note() { printf '%s%s%s\n' "$DIM" "$1" "$RESET"; }

# 1) binary on PATH
mkdir -p "$BIN_DIR"
ln -sf "$REPO/bin/aimx" "$BIN_DIR/aimx"
say "linked $BIN_DIR/aimx -> $REPO/bin/aimx"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) printf '%s%s%s\n' "$YELLOW" "note: $BIN_DIR is not on your PATH yet — add it to your shell rc." "$RESET" ;;
esac

echo
say "done. running doctor:"
echo
exec "$BIN_DIR/aimx" doctor
