# Server bootstrap

Idempotent setup scripts for a rebuilt server. Everything they install and
every piece of state they produce stays inside this directory, so it survives
a home-directory wipe as long as this directory is on a persistent mount.

## Usage

```bash
bash init.sh          # the default targets — Claude Code only
bash init.sh vim      # Neovim + LazyVim
bash init.sh all      # everything
bash init.sh --list   # show targets and which are default
```

Then open a new shell. Each script appends a marked block to `~/.bashrc` and
`~/.zshrc` that sources its `env.sh`.

## Configuration

`init.conf` sets what a bare `bash init.sh` does:

```sh
DEFAULT_TARGETS="cc"
```

Neovim is left out on purpose — it is a ~200 MB download plus a long plugin
sync, and a rebuilt server usually just needs Claude Code back. Add `vim` to
the list if you want both every time.

Any variable the build scripts accept can also be exported from `init.conf`
(`NO_RC`, `CLAUDE_VERSION`, `SKIP_SYNC`, …) and applies to every target.

Each build script also takes `--help` and prints its own options:

```bash
bash build/build.cc.sh --help
```

Each `build/build.<name>.sh` is automatically a target called `<name>`; drop a
new one in and it shows up in `--list` with no other changes.

## Layout

`init.sh` is the only entry point. The build scripts live in `build/`; the
directories they produce sit at the root, where you actually use them.

```
init/
  init.sh          the entry point — runs the build scripts below
  init.conf        which targets run by default
  build/
    build.cc.sh    Claude Code
    build.vim.sh   Neovim + LazyVim
  skills/          personal Claude Code skills, tracked in git
  cc/              CLAUDE_CONFIG_DIR — login, sessions, memory, settings
    .claude.json     account, MCP servers, per-project config
    .credentials.json
    projects/        session transcripts and memory
    settings.json
    env.sh           exports CLAUDE_CONFIG_DIR, extends PATH
  nvim/            Neovim installation root
    app/nvim/        the Neovim binaries
    config/nvim/     LazyVim configuration
    data/nvim/       plugins and Mason tools
    state/nvim/      shada, undo history, logs
    cache/nvim/
    bin/nvim         launcher; sets the XDG paths, then execs Neovim
    env.sh           puts bin/ on PATH — adds `nvim`, nothing else
```

`cc/` and `nvim/` are generated. They hold your login and your editor state —
back them up, but do not commit them.

## Options

`build.cc.sh`

| Variable | Effect |
| --- | --- |
| `CC_DIR` | Use a different state directory instead of `./cc` |
| `CLAUDE_VERSION` | Pin a release channel or version |
| `FORCE=1` | Reinstall the `claude` binary even if it already works |
| `NO_RC=1` | Do not touch `~/.bashrc` / `~/.zshrc` |

`build.vim.sh`

| Variable | Effect |
| --- | --- |
| `NVIM_ROOT` | Use a different install root instead of `./nvim` |
| `FORCE=1` | Reinstall Neovim and the LazyVim starter |
| `SKIP_SYNC=1` | Skip plugin download during the build |
| `NO_RC=1` | Do not touch `~/.bashrc` / `~/.zshrc` |

## Relocatable

Nothing here hardcodes a path. Every script resolves its own directory from
`${BASH_SOURCE[0]}`, and both generated `env.sh` files and `nvim/bin/nvim` do
the same at runtime — so this tree can be moved, renamed, or mounted at a
different path and keep working with no re-run.

The single exception is the block each script appends to `~/.bashrc` and
`~/.zshrc`. Your shell rc lives outside the tree and has no other way to find
it, so that one line is absolute. It is keyed on the resolved path, so after
moving the tree just re-run `init.sh` and the block is repointed in place.

Use `NO_RC=1` to skip touching the shell rc entirely.

The symlinks `build.cc.sh` creates from `cc/skills/` to `skills/` are absolute
for the same reason; a re-run after a move repoints them too.

## Notes

- `build.vim.sh` sets `XDG_CONFIG_HOME` and friends inside the `nvim` launcher
  rather than in your shell, so no other tool's config gets redirected.
- Neovim and the system Vim are kept separate. `nvim/env.sh` adds only `nvim`
  to `PATH` — no `vi`/`vim` aliases, no `EDITOR` — so `vim` still runs
  `/usr/bin/vim` with your own `~/.vimrc`. To make Neovim the default editor
  for git and friends, add `export EDITOR=nvim` to your shell rc yourself.
- `build.cc.sh` reinstalls the `claude` binary into `~/.local/bin` when it is
  missing; only the state directory is persistent.
- On first run, `build.cc.sh` imports existing state from a previous
  `$CLAUDE_CONFIG_DIR` or from `~/.claude`. It copies; it never deletes.
- The migrated `cc/.claude.json` records absolute paths for the *projects* you
  have used Claude in. Those point at your work directories, not at this tree,
  and do not affect relocatability.