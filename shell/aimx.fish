# aimx — fish shortcut.
# Install:  cp shell/aimx.fish ~/.config/fish/functions/ax.fish
# Then `ax` opens the panel (same as `aimx`).
function ax --description 'ai-memory interactive panel (aimx)'
    aimx $argv
end
