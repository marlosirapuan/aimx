# aimx

An interactive panel (TUI) for [ai-memory](https://github.com/akitaonrails/ai-memory).

Run `aimx` inside any project and it shows you the current context and a menu
with everything you can do — so you never have to memorize ai-memory commands.

![aimx panel](docs/screenshot.png)

## What it does

On launch it prints a **dashboard** — resolved scope (workspace/project),
whether the server is up and its counters, the workstreams in this checkout,
and how many handoffs are open — then an **fzf menu** that wraps the ai-memory
CLI:

| menu entry | runs |
|------------|------|
| 🔎 Search the wiki | `ai-memory search` (results shown in fzf with a live preview) |
| 🕑 Recent pages | the current project's wiki pages, newest first, with preview |
| 📄 Read a wiki page | `ai-memory read-page` |
| 🧵 Workstreams in this repo | `ai-memory workstreams` |
| ▶️ Resume a workstream | `ai-memory resume` |
| ✨ New workstream | `ai-memory run --new <name> claude` |
| 🔁 Continue the last one | `ai-memory continue` |
| 🚀 Open in another harness | `ai-memory run <harness>` |
| ✏️ Rename a workstream | `ai-memory rename-workstream` |
| 📜 Search the workstream ledger | `ai-memory workstream-search` |
| 🤝 Open handoffs | `ai-memory handoffs` |
| 📊 Server status | `ai-memory status` |
| 🗂 All projects | `ai-memory list-projects` |

**Menu hotkeys:** `^R` resume · `^N` new workstream · `^F` search.
**Preview:** search results and recent pages render in a side panel while you
navigate; `Enter` opens the full page in your pager.

## Requirements

- **macOS** or Linux (developed and tested on macOS).
- **[ai-memory](https://github.com/akitaonrails/ai-memory)** installed and its
  server running (open the AI Memory app, or `ai-memory serve`).
- **bash** (the script is bash; your login shell can be anything).
- **[fzf](https://github.com/junegunn/fzf)** — recommended. Without it, aimx
  falls back to a plain numbered menu (no preview, no hotkeys).
- **[jq](https://jqlang.github.io/jq/)** — recommended, for search results with
  preview. Without it, search prints a plain list.
- **git** — optional; improves how recent-pages is scoped to the current project.

On macOS:

```sh
brew install fzf jq        # ai-memory: see its own install guide
```

## Install

Clone, then run the installer (symlinks the binary onto your PATH and wires the
shell shortcut for your shell):

```sh
git clone https://github.com/marlosirapuan/aimx.git ~/Developer/aimx
cd ~/Developer/aimx
./install.sh
```

The installer:

1. symlinks `bin/aimx` into `~/.local/bin` (override with `BIN_DIR=...`),
2. installs the `ax` shortcut for your shell (fish or zsh),
3. runs `aimx doctor`.

> Make sure `~/.local/bin` is on your `PATH`. If it isn't, add it to your shell
> rc (fish: `fish_add_path ~/.local/bin`; zsh: `export PATH="$HOME/.local/bin:$PATH"`).

### Manual install

If you'd rather not run the installer:

```sh
# 1) put the binary on your PATH
ln -sf "$PWD/bin/aimx" ~/.local/bin/aimx

# 2a) fish shortcut
cp shell/aimx.fish ~/.config/fish/functions/ax.fish

# 2b) zsh shortcut
echo "source \"$PWD/shell/aimx.zsh\"" >> ~/.zshrc
```

## Shell shortcut

Both shells get an `ax` alias for `aimx`:

- **fish** (`shell/aimx.fish`): a `function ax` whose `--description` shows up in
  fish's autocompletion.
- **zsh** (`shell/aimx.zsh`): an `ax()` function.

Is zsh the alternative to fish? Yes — zsh is the default login shell on modern
macOS, so if you don't use fish, the zsh shortcut is the one for you. (bash and
others can just call `aimx` directly; it's a normal command on your PATH.)

## Usage

```sh
aimx            # open the panel in the current project (cwd)
ax              # same thing, via the shell shortcut
aimx doctor     # verify prerequisites and wiring
aimx --lang en  # use English for this run (default is pt-BR)
aimx --help     # usage
aimx --version  # version
```

Always run it from **inside a project** (a git repo or a directory covered by a
`.ai-memory.toml`): ai-memory resolves which project's memory you see from the
current directory.

### Language

The interface is **Brazilian Portuguese (pt-BR) by default**, with English
available. Pick per run, or set a default in your shell:

```sh
aimx --lang en          # English, just this run
aimx --lang pt          # Portuguese, just this run
export AIMX_LANG=en     # default to English (zsh/bash rc)
set -gx AIMX_LANG en     # default to English (fish)
```

Both the panel and `aimx doctor` honor the setting; the current language is
shown in the panel header and the doctor banner.

### Environment variables

| var | default | purpose |
|-----|---------|---------|
| `AIMX_LANG` | `pt` | interface language: `pt` (default) or `en` |
| `AIM_BIN` | `ai-memory` | path to the ai-memory binary |
| `PAGER` | `less -R` | pager used to open pages |
| `BIN_DIR` | `~/.local/bin` | where `install.sh` links the binary |

## Troubleshooting

Run the built-in checks:

```sh
aimx doctor
```

It verifies: bash, the `ai-memory` binary and its version, whether the server is
reachable, `fzf`, `jq`, `git`, whether `aimx` is on your PATH, `~/.local/bin` on
PATH, the `ax` shell shortcut, and whether the current directory resolves to a
project scope — printing a `→` hint for anything that needs fixing.

Common fixes:

- **server did not respond** — start ai-memory (open the AI Memory app, or
  `ai-memory serve`), or set `AI_MEMORY_SERVER_URL` for a remote server.
- **fzf / jq not found** — `brew install fzf jq`.
- **aimx not on PATH** — re-run `./install.sh`, or symlink `bin/aimx` yourself.
- **scope not resolved here** — you're outside a project; `cd` into one.

## How it works

aimx is a single bash script (`bin/aimx`) that shells out to the ai-memory CLI.
It stores nothing of its own and has no network access beyond what ai-memory
does. "Recent pages" reads the local ai-memory wiki directory (reported by
`ai-memory status`) and scopes to the current project via its `_meta.md`.

## License

MIT — see [LICENSE](LICENSE).
