# aimx — fish shortcut.
# Install:  cp shell/aimx.fish ~/.config/fish/functions/ax.fish
# Then `ax` opens the panel (same as `aimx`).
#
# Language is pt-BR by default. To default to English, uncomment:
#   set -gx AIMX_LANG en
# Or per run: `aimx --lang en`.
function ax --description 'ai-memory interactive panel (aimx)'
    aimx $argv
end
