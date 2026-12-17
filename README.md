# aimx

An interactive panel (TUI) for [ai-memory](https://github.com/akitaonrails/ai-memory).

Run `aimx` inside any project and it shows you the current context and a menu
with everything you can do — so you never have to memorize ai-memory commands.

![aimx panel](docs/screenshot.png)

## What it does

On launch it prints a **dashboard** — resolved scope (workspace/project) and
where it comes from (a `.ai-memory.toml` marker, the git remote, or the folder
name), whether the server is up and its counters, the workstreams in this
checkout, and how many handoffs are open — then an **fzf menu** that wraps the
ai-memory CLI:

| menu entry | runs |
|------------|------|
| 🕑 Recent pages | the current project's wiki pages, newest first, with preview |
| 🧵 Workstreams in this repo | `ai-memory workstreams` |
| ▶️ Resume a workstream | `ai-memory resume` |
| 🔁 Continue the last one | `ai-memory continue` |
| ✨ New workstream | `ai-memory run --new <name> claude` |
| ✏️ Rename a workstream | `ai-memory rename-workstream` |
| 📜 Search the workstream ledger | `ai-memory workstream-search` |
| 🚀 Open in another harness | `ai-memory run <harness>` |
| 🧷 Adopt a Claude session | a session opened with plain `claude`, by its `--resume` id (see below) |
| 🤝 Open handoffs | `ai-memory handoffs` |
| 🏷 This project's workspace | shows the `.ai-memory.toml` marker, or creates one in an existing or new workspace |
| 🗂 All projects | `ai-memory list-projects`, grouped by workspace with the current scope marked (raw table without jq) |
| 📊 Server status | `ai-memory status` |
| 🔎 Search the wiki | `ai-memory search` (results shown in fzf with a live preview) |
| 📄 Read a wiki page | `ai-memory read-page` |

The entries are grouped (workstreams · sessions and harnesses · project and
server · wiki) under dimmed dividers, with Recent pages on top. Picking a
divider just reopens the menu; the numbered fallback menu leaves them unnumbered.

**Menu hotkeys:** `^R` resume · `^N` new workstream · `^F` search.
**Preview:** search results and recent pages render in a side panel while you
navigate; `Enter` opens the full page in your pager.

### Adopting a plain Claude session

When you quit a Claude Code session you started without ai-memory, Claude
prints `claude --resume <id>`. The **🧷 Adopt a Claude session** entry takes
that id (paste the bare UUID or the whole line), or press Enter to pick from
this directory's Claude sessions, newest first. Then choose:

- **continue in the current workstream**: `ai-memory run claude --resume <id>`;
- **continue in a new workstream**: `ai-memory run --new <name> claude --resume <id>`;
- **only import its history** into memory, without resuming it:
  `ai-memory backfill --session <id> --force`, after a `--dry-run` preview
  and a `[y/N]` confirmation.

Run it from the directory where that session was opened: Claude only resumes a
session from its own directory, and aimx stops and names the right one when the
id belongs to another. Close any Claude that still has the session open first.
aimx finds transcripts under `$CLAUDE_CONFIG_DIR/projects` (default
`~/.claude/projects`).

### Workspaces

ai-memory has no standalone "create workspace" command: a workspace comes into
being when a project is assigned to it, and the way to assign one is the
`.ai-memory.toml` marker at the checkout root. The **🏷 workspace** entry:

- **marker found** — prints it (path and contents);
- **marker in a folder above the repo** (one marker grouping several repos,
  e.g. `~/work/.ai-memory.toml` with `workspace = "work"`) — prints it and
  offers a marker of the repo's own, to pin a shorter project name or a
  different workspace. The nearest marker wins on its own and nothing is
  inherited (a repo marker with only `project` would silently drop the repo
  into `default`), so aimx always writes the workspace, and lists the folder's
  workspace first, labelled "(from the folder above)", without preselecting
  it. A marker inside the repo (its root, or a mono-repo package) is the
  repo's own and is just shown;
- **no marker** — shows where it would go and lets you pick:
  - an **existing workspace** (listed from `ai-memory list-projects`, needs jq),
  - a **new workspace** (you type the name), or
  - `ai-memory project init`, to answer its own prompts instead.

  For a workspace you picked, aimx asks the project name (Enter keeps the
  derived one), shows the file, and writes it only after you confirm. Names
  must match `^[a-z0-9][a-z0-9._-]*$`, as ai-memory recommends. Like
  `project init`, it writes only `workspace` and `project` and never
  overwrites an existing marker. Commit the file so every checkout and
  worktree routes the same way.

Changing the workspace only affects new captures: memory already recorded stays
in the old workspace until you move it with `ai-memory move-project`. When the
project already has memory under its old scope (same project name), aimx says
so after writing the marker and offers to run `move-project` right there.
`move-project` has no dry run, so aimx first says which kind of move it will
be and what can be recovered:

- **full move** (the destination has no project with that name) — the project
  keeps its id and everything comes along: pages, sessions, observations,
  handoffs and history. Nothing is lost, and you can undo it by moving it back
  (aimx prints that command), as long as nothing recreates the project in the
  old workspace first — a capture under the old scope does.
- **merge** (the destination already has that project) — only durable pages
  are copied and the source is purged; it cannot be undone. The source's
  files (pages and session summaries) stay in the wiki's own git history, in
  the `pre-move-project` commit, and aimx prints the `git` commands to find
  and read them. What lives only in the database — the source's sessions,
  observations and handoffs — is lost for good.

Either way it runs only if you type the destination workspace name. Anything
else skips it and prints the command for later.

If you keep the workspace and only change the project name (say, a shorter
one), that is a rename, not a move: aimx offers to run
`ai-memory rename-project` instead. A rename only changes the name (nothing is
lost, and you can rename it back), so a plain `[y/N]` confirms it. If a project
with the new name already exists in that workspace, the rename would collide,
so aimx says so and does nothing.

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

Clone, then run the installer (symlinks the binary onto your PATH):

```sh
git clone https://github.com/marlosirapuan/aimx.git ~/Developer/aimx
cd ~/Developer/aimx
./install.sh
```

The installer:

1. symlinks `bin/aimx` into `~/.local/bin` (override with `BIN_DIR=...`),
2. runs `aimx doctor`.

> Make sure `~/.local/bin` is on your `PATH`. If it isn't, add it to your shell
> rc (fish: `fish_add_path ~/.local/bin`; zsh: `export PATH="$HOME/.local/bin:$PATH"`).

### Manual install

If you'd rather not run the installer:

```sh
# put the binary on your PATH
ln -sf "$PWD/bin/aimx" ~/.local/bin/aimx
```

## Usage

```sh
aimx            # open the panel in the current project (cwd)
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
PATH, and whether the current directory resolves to a project scope — printing a
`→` hint for anything that needs fixing.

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
