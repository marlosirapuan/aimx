#!/usr/bin/env bash
# aimx installer — symlinks the binary onto your PATH and wires the shell shortcut.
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

# 2) shell shortcut 'ax'
shell_name="$(basename "${SHELL:-}")"
case "$shell_name" in
  fish)
    dest="$HOME/.config/fish/functions/ax.fish"
    mkdir -p "$(dirname "$dest")"
    cp "$REPO/shell/aimx.fish" "$dest"
    say "installed fish shortcut: $dest  (use: ax)"
    note "open a new shell, or: source $dest" ;;
  zsh)
    line="source \"$REPO/shell/aimx.zsh\""
    if ! grep -qsF "$line" "$HOME/.zshrc" 2>/dev/null; then
      printf '\n# aimx shortcut\n%s\n' "$line" >> "$HOME/.zshrc"
      say "added zsh shortcut to ~/.zshrc  (use: ax)"
    else
      say "zsh shortcut already in ~/.zshrc"
    fi
    note "open a new shell, or: source ~/.zshrc" ;;
  *)
    note "shell '$shell_name': no shortcut template — just call 'aimx' (it is on PATH)." ;;
esac

echo
say "done. running doctor:"
echo
exec "$BIN_DIR/aimx" doctor
