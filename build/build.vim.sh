#!/usr/bin/env bash
set -Eeuo pipefail
IFS=$'\n\t'

# build.vim.sh — portable Neovim + LazyVim, entirely on a persistent mount.
#
# Cloud workspaces rebuild the home directory on every start, which wipes
# ~/.config/nvim and ~/.local/share/nvim. This script keeps the editor, its
# configuration, its plugins and its state in an `nvim/` directory in the
# project root, so a rebuilt server only needs one re-run.
#
# Layout:
#   <project root>/
#     init.sh             runs this and every other build script
#     build/build.vim.sh  this script
#     nvim/
#       app/nvim/       Neovim binaries
#       config/nvim/    LazyVim configuration
#       data/nvim/      Plugins, Mason tools, etc.
#       state/nvim/     State, shada, logs, undo history
#       cache/nvim/     Cache
#       bin/nvim        Portable launcher
#       env.sh          Sourced by your shell rc; puts `nvim` on PATH
#
# Normally you do not call this directly — run `bash init.sh vim` from the
# project root. Running it on its own works too; it locates the project root as
# its own parent directory, so this tree can be moved or remounted at a
# different path without regenerating anything.
#
# Optional:
#   NVIM_ROOT=<some/other/dir>  install somewhere other than <project root>/nvim
#   FORCE=1                     reinstall Neovim and the LazyVim starter
#   SKIP_SYNC=1                 do not download plugins during the build
#   NO_RC=1                     do not touch ~/.bashrc or ~/.zshrc

case "${1:-}" in
  -h|--help)
    # The header comment block, from its first line to the blank line that
    # ends it, with the leading '# ' stripped.
    sed -n '/^# build\.vim\.sh/,/^$/p' "$0" | sed 's/^#\{0,1\} \{0,1\}//'
    exit 0
    ;;
esac

log() {
  printf '\033[1;34m==>\033[0m %s\n' "$*"
}

warn() {
  printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2
}

die() {
  printf '\033[1;31merror:\033[0m %s\n' "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd -P)"   # build/ lives one level down
NVIM_ROOT="${NVIM_ROOT:-${ROOT_DIR}/nvim}"
FORCE="${FORCE:-0}"
SKIP_SYNC="${SKIP_SYNC:-0}"
NO_RC="${NO_RC:-0}"
RC_MARKER="# >>> neovim (managed by build.vim.sh) >>>"

mkdir -p "$NVIM_ROOT"
NVIM_ROOT="$(cd "$NVIM_ROOT" && pwd -P)"

APP_DIR="$NVIM_ROOT/app"
BIN_DIR="$NVIM_ROOT/bin"
CONFIG_HOME="$NVIM_ROOT/config"
DATA_HOME="$NVIM_ROOT/data"
STATE_HOME="$NVIM_ROOT/state"
CACHE_HOME="$NVIM_ROOT/cache"
NVIM_APP_DIR="$APP_DIR/nvim"
NVIM_CONFIG_DIR="$CONFIG_HOME/nvim"
ENV_FILE="$NVIM_ROOT/env.sh"

require_command uname
require_command curl
require_command git
require_command tar
require_command mktemp

if [[ "$(uname -s)" != "Linux" ]]; then
  die "This build script currently supports Linux only."
fi

case "$(uname -m)" in
  x86_64|amd64)
    NVIM_ARCH="x86_64"
    ;;
  aarch64|arm64)
    NVIM_ARCH="arm64"
    ;;
  *)
    die "Unsupported CPU architecture: $(uname -m)"
    ;;
esac

log "Installation root: $NVIM_ROOT"

touch "$NVIM_ROOT/.write-test" 2>/dev/null ||
  die "$NVIM_ROOT is not writable by $(id -un)"
rm -f "$NVIM_ROOT/.write-test"

case "$NVIM_ROOT" in
  "$HOME"/*|/tmp/*)
    warn "This root looks temporary. If it is wiped on rebuild, move"
    warn "build.vim.sh onto your persistent mount and re-run it from there."
    ;;
esac

mkdir -p \
  "$APP_DIR" \
  "$BIN_DIR" \
  "$CONFIG_HOME" \
  "$DATA_HOME" \
  "$STATE_HOME" \
  "$CACHE_HOME"

TMP_DIR="$(mktemp -d "$NVIM_ROOT/.build-tmp.XXXXXX")"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

install_neovim() {
  local archive="$TMP_DIR/nvim.tar.gz"
  local extracted="$TMP_DIR/nvim"
  local url="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz"

  log "Downloading the latest stable Neovim for Linux ${NVIM_ARCH}"
  curl \
    --fail \
    --location \
    --retry 3 \
    --retry-delay 2 \
    --output "$archive" \
    "$url"

  mkdir -p "$extracted"
  tar -xzf "$archive" --strip-components=1 -C "$extracted"

  [[ -x "$extracted/bin/nvim" ]] ||
    die "The downloaded Neovim archive did not contain bin/nvim."

  rm -rf "$NVIM_APP_DIR"
  mv "$extracted" "$NVIM_APP_DIR"
}

if [[ "$FORCE" == "1" || ! -x "$NVIM_APP_DIR/bin/nvim" ]]; then
  install_neovim
else
  log "Neovim is already installed; keeping $NVIM_APP_DIR"
fi

install_lazyvim() {
  log "Installing the LazyVim starter"
  # FORCE=1 on an existing tree means discarding whatever you edited in there.
  if [[ -d "$NVIM_CONFIG_DIR" ]]; then
    warn "Replacing $NVIM_CONFIG_DIR — local edits to the config are lost."
  fi
  rm -rf "$NVIM_CONFIG_DIR"

  git clone \
    --depth 1 \
    --filter=blob:none \
    https://github.com/LazyVim/starter.git \
    "$NVIM_CONFIG_DIR"

  # The starter is a template, not a repository we need to track.
  rm -rf "$NVIM_CONFIG_DIR/.git"
}

if [[ "$FORCE" == "1" || ! -f "$NVIM_CONFIG_DIR/init.lua" ]]; then
  install_lazyvim
else
  log "LazyVim configuration already exists; keeping $NVIM_CONFIG_DIR"
fi

# Enable LazyVim's official Python extra.
# Keeping this in a separate managed file avoids modifying starter internals.
mkdir -p "$NVIM_CONFIG_DIR/lua/plugins"
cat > "$NVIM_CONFIG_DIR/lua/plugins/python.lua" <<'LUA'
return {
  { import = "lazyvim.plugins.extras.lang.python" },
}
LUA

# Portable launcher. It redirects all Neovim XDG paths into NVIM_ROOT so
# plugins, Mason packages, state and cache remain on the mounted filesystem.
# The redirection lives here rather than in env.sh, because exporting
# XDG_CONFIG_HOME into the shell would move every other tool's config too.
cat > "$BIN_DIR/nvim" <<'SH'
#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"

export XDG_CONFIG_HOME="$ROOT/config"
export XDG_DATA_HOME="$ROOT/data"
export XDG_STATE_HOME="$ROOT/state"
export XDG_CACHE_HOME="$ROOT/cache"

# Mason-installed language servers and tools become available to Neovim.
export PATH="$ROOT/data/nvim/mason/bin:$ROOT/app/nvim/bin:$PATH"

exec "$ROOT/app/nvim/bin/nvim" "$@"
SH
chmod +x "$BIN_DIR/nvim"

# Shell activation file. It only adds `nvim` to PATH; the launcher above is
# what sets the XDG paths.
#
# Deliberately no `vi`/`vim` aliases: the system Vim stays exactly as it was.
# `nvim` is the only command this adds, and bin/ holds nothing else, so putting
# it first on PATH cannot shadow anything.
cat > "$ENV_FILE" <<'SH'
# Written by build.vim.sh. Sourced by your shell rc; lives on persistent storage.
# Adds `nvim` only. `vi` and `vim` are left alone and still run the system Vim.
_NVIM_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd -P)"

case ":$PATH:" in
  *":$_NVIM_ROOT/bin:"*) ;;
  *) export PATH="$_NVIM_ROOT/bin:$PATH" ;;
esac

# EDITOR is left to you. To have git and friends open Neovim, add to your rc:
#   export EDITOR=nvim

unset _NVIM_ROOT
SH
chmod +x "$ENV_FILE"

# activate.sh is kept as an alias for the previous name.
ln -sfn env.sh "$NVIM_ROOT/activate.sh"

# The one place an absolute path is unavoidable: your shell rc has no other way
# to find the mount. Keyed on the resolved path rather than the marker, so
# moving this tree and re-running actually repoints the block.
if [[ "$NO_RC" != "1" ]]; then
  for RC in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [[ -e "$RC" || "$RC" == "$HOME/.bashrc" ]] || continue
    if grep -qF ". \"$ENV_FILE\"" "$RC" 2>/dev/null; then
      continue                      # already points at this tree
    fi
    # Drop a block written by an earlier run pointing somewhere else.
    if grep -q '^# >>> neovim' "$RC" 2>/dev/null; then
      tmp="$(mktemp)"
      sed '/^# >>> neovim/,/^# <<< neovim/d' "$RC" > "$tmp" && mv "$tmp" "$RC"
      log "Repointed the stale neovim block in $(basename "$RC")"
    fi
    printf '\n%s\n[ -f "%s" ] && . "%s"\n# <<< neovim <<<\n' \
      "$RC_MARKER" "$ENV_FILE" "$ENV_FILE" >> "$RC"
    log "Hooked $(basename "$RC")"
  done
fi

log "Installed $("$BIN_DIR/nvim" --version | head -n 1)"

# LazyVim needs these for some features. They are warnings rather than hard
# failures because the basic editor can still start without all of them.
command -v rg >/dev/null 2>&1 ||
  warn "ripgrep (rg) is missing; project-wide text search may be unavailable."

if ! command -v fd >/dev/null 2>&1 && ! command -v fdfind >/dev/null 2>&1; then
  warn "fd is missing; fuzzy file finding may use a slower fallback."
fi

if ! command -v cc >/dev/null 2>&1 && ! command -v gcc >/dev/null 2>&1 && ! command -v clang >/dev/null 2>&1; then
  warn "No C compiler was found; some Tree-sitter parsers may fail to build."
fi

if ! command -v node >/dev/null 2>&1 && ! command -v npm >/dev/null 2>&1; then
  warn "Node.js/npm is missing; Mason may be unable to install the default Pyright package."
fi

if [[ "$SKIP_SYNC" != "1" ]]; then
  log "Installing and synchronising LazyVim plugins"
  "$BIN_DIR/nvim" --headless "+Lazy! sync" +qa
else
  warn "Plugin synchronisation skipped because SKIP_SYNC=1."
fi

cat <<EOF

Installation complete.

Run LazyVim:
  "$BIN_DIR/nvim" .

Or load it into the current shell (new shells are automatic):
  . "$ENV_FILE"
  nvim .

Useful checks inside Neovim:
  :LazyHealth
  :Mason
  :LspInfo

Python support is enabled through:
  lazyvim.plugins.extras.lang.python

Persistent installation root:
  $NVIM_ROOT
EOF
