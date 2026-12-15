# aimx — zsh shortcut.
# Install:  echo "source /path/to/aimx/shell/aimx.zsh" >> ~/.zshrc
# Then `ax` opens the panel (same as `aimx`).
#
# Language is pt-BR by default. To default to English, uncomment:
#   export AIMX_LANG=en
# Or per run: `aimx --lang en`.
ax() { command aimx "$@"; }
