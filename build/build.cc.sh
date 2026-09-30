#!/usr/bin/env bash
set -Eeuo pipefail

# build.cc.sh — Claude Code with all of its state on a persistent mount.
#
# Cloud workspaces and dev containers rebuild the home directory on every
# start. That wipes ~/.claude, so you lose your login, your session history and
# Claude's accumulated memory. This script keeps all of that in a `cc/`
# directory in the project root, so a rebuilt server only needs one re-run.
#
# Layout:
#   <project root>/
#     init.sh            runs this and every other build script
#     build/build.cc.sh  this script
#     skills/            personal skills, symlinked into cc/skills/
#     cc/                CLAUDE_CONFIG_DIR
#       .claude.json       account, MCP servers, per-project config
#       .credentials.json
#       projects/          session transcripts and memory
#       settings.json
#       env.sh             sourced by your shell rc; exports CLAUDE_CONFIG_DIR
#
# Normally you do not call this directly — run `bash init.sh cc` from the
# project root. Running it on its own works too; it locates the project root as
# its own parent directory, so this tree can be moved or remounted at a
# different path without regenerating anything.
#
# The `claude` binary itself is not persistent — it is reinstalled into
# ~/.local/bin whenever it is missing. Only the state directory has to survive.
#
# Optional:
#   CC_DIR=<some/other/dir>  keep state somewhere other than <project root>/cc
#   CLAUDE_VERSION=stable    pin a release channel or version
#   FORCE=1                  reinstall the binary even if it already works
#   NO_RC=1                  do not touch ~/.bashrc or ~/.zshrc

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

case "${1:-}" in
  -h|--help)
    # The header comment block, from its first line to the blank line that
    # ends it, with the leading '# ' stripped.
    sed -n '/^# build\.cc\.sh/,/^$/p' "$0" | sed 's/^#\{0,1\} \{0,1\}//'
    exit 0
    ;;
esac

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd -P)"   # build/ lives one level down
CC_DIR="${CC_DIR:-${ROOT_DIR}/cc}"
FORCE="${FORCE:-0}"
NO_RC="${NO_RC:-0}"
RC_MARKER="# >>> claude code (managed by build.cc.sh) >>>"

mkdir -p "$CC_DIR"
CC_DIR="$(cd "$CC_DIR" && pwd -P)"

LOCAL_BIN="$HOME/.local/bin"
ENV_FILE="$CC_DIR/env.sh"
SETTINGS="$CC_DIR/settings.json"

log "Configuration directory: $CC_DIR"

touch "$CC_DIR/.write-test" 2>/dev/null ||
  die "$CC_DIR is not writable by $(id -un)"
rm -f "$CC_DIR/.write-test"

case "$CC_DIR" in
  "$HOME"/*|/tmp/*)
    warn "This directory looks temporary. If it is wiped on rebuild, move"
    warn "this tree onto your persistent mount and re-run it from there."
    ;;
esac

# --- existing state ---------------------------------------------------------
# On the very first run, adopt whatever is already on the machine so an
# established login and history carry over. Copies only; nothing is deleted,
# and nothing already in CC_DIR is overwritten.
import_existing_state() {
  local src="$1" label="$2"

  [[ -d "$src" ]] || return 0
  [[ "$(cd "$src" && pwd -P)" != "$CC_DIR" ]] || return 0

  log "Importing existing state from $label"
  # -n keeps anything already here; the dot copies dotfiles too.
  cp -Rn "$src"/. "$CC_DIR"/ 2>/dev/null || true

  # In a default install the project index sits beside the directory, not in it.
  if [[ -f "$HOME/.claude.json" && ! -f "$CC_DIR/.claude.json" ]]; then
    cp "$HOME/.claude.json" "$CC_DIR/.claude.json"
  fi
}

if [[ ! -e "$CC_DIR/.claude.json" && ! -e "$CC_DIR/.credentials.json" ]]; then
  if [[ -n "${CLAUDE_CONFIG_DIR:-}" ]]; then
    import_existing_state "$CLAUDE_CONFIG_DIR" "\$CLAUDE_CONFIG_DIR ($CLAUDE_CONFIG_DIR)"
  else
    import_existing_state "$HOME/.claude" "~/.claude"
  fi
fi

# --- environment ------------------------------------------------------------
# Exported here for the rest of this run, and written to env.sh for every
# future shell.
export CLAUDE_CONFIG_DIR="$CC_DIR"
case ":$PATH:" in
  *":$LOCAL_BIN:"*) ;;
  *) export PATH="$LOCAL_BIN:$PATH" ;;
esac

cat > "$ENV_FILE" <<SH
# Written by build.cc.sh. Sourced by your shell rc; lives on persistent storage.
_CC_DIR="\$(cd -- "\$(dirname -- "\${BASH_SOURCE[0]:-\$0}")" && pwd -P)"
export CLAUDE_CONFIG_DIR="\$_CC_DIR"

case ":\$PATH:" in
  *":$LOCAL_BIN:"*) ;;
  *) export PATH="$LOCAL_BIN:\$PATH" ;;
esac

unset _CC_DIR
SH
chmod +x "$ENV_FILE"
log "Wrote env.sh"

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
    if grep -q '^# >>> claude code' "$RC" 2>/dev/null; then
      tmp="$(mktemp)"
      sed '/^# >>> claude code/,/^# <<< claude code/d' "$RC" > "$tmp" && mv "$tmp" "$RC"
      log "Repointed the stale claude code block in $(basename "$RC")"
    fi
    printf '\n%s\n[ -f "%s" ] && . "%s"\n# <<< claude code <<<\n' \
      "$RC_MARKER" "$ENV_FILE" "$ENV_FILE" >> "$RC"
    log "Hooked $(basename "$RC")"
  done
fi

# --- the binary -------------------------------------------------------------
claude_works() {
  command -v claude >/dev/null 2>&1 && claude --version >/dev/null 2>&1
}

install_claude() {
  command -v curl >/dev/null 2>&1 || die "curl is required to install Claude Code"

  if [[ -n "${CLAUDE_VERSION:-}" ]]; then
    log "Downloading Claude Code ($CLAUDE_VERSION)"
    curl -fsSL https://claude.ai/install.sh | bash -s "$CLAUDE_VERSION" ||
      die "Installer failed — check network access to claude.ai"
  else
    log "Downloading the latest Claude Code"
    curl -fsSL https://claude.ai/install.sh | bash ||
      die "Installer failed — check network access to claude.ai"
  fi

  hash -r
}

if [[ "$FORCE" != "1" ]] && claude_works; then
  log "Claude Code is already installed; keeping $(command -v claude)"
else
  if [[ "$FORCE" != "1" ]] && command -v claude >/dev/null 2>&1; then
    warn "claude was found at $(command -v claude) but will not run; reinstalling."
  fi
  install_claude
  claude_works ||
    die "The install finished but 'claude' still will not run — is $LOCAL_BIN on PATH?"
fi

log "Installed $(claude --version)"

# --- plugins ----------------------------------------------------------------
# Marketplaces and plugin files live under CLAUDE_CONFIG_DIR, so once installed
# they persist with the rest of the state; on re-runs these are no-ops. A
# failure here is not fatal — the plugin can always be installed later from
# inside a session.
ensure_plugin() {
  local marketplace_repo="$1" plugin_ref="$2"

  if claude plugin list 2>/dev/null | grep -qF "$plugin_ref"; then
    log "Plugin $plugin_ref is already installed"
    return 0
  fi

  claude plugin marketplace add "$marketplace_repo" || {
    warn "Could not add marketplace $marketplace_repo; skipping $plugin_ref."
    return 0
  }
  if claude plugin install "$plugin_ref"; then
    log "Installed plugin $plugin_ref"
  else
    warn "Plugin install failed — run 'claude plugin install $plugin_ref' later."
  fi
}

ensure_plugin anthropics/claude-plugins-official superpowers@claude-plugins-official
ensure_plugin forrestchang/andrej-karpathy-skills andrej-karpathy-skills@karpathy-skills

# --- skills -----------------------------------------------------------------
# Personal skills are tracked in <project root>/skills/ and linked, one
# directory each, into CLAUDE_CONFIG_DIR so every project picks them up. Links
# are absolute; re-running after a move repoints them.
SKILLS_SRC="$ROOT_DIR/skills"
SKILLS_DST="$CC_DIR/skills"
if [[ -d "$SKILLS_SRC" ]]; then
  mkdir -p "$SKILLS_DST"
  for src in "$SKILLS_SRC"/*/; do
    [[ -f "$src/SKILL.md" ]] || continue
    src="${src%/}"
    dst="$SKILLS_DST/$(basename "$src")"
    if [[ -L "$dst" ]]; then
      if [[ "$(readlink "$dst")" == "$src" ]]; then
        continue
      fi
      rm "$dst"
    elif [[ -e "$dst" ]]; then
      warn "$dst exists and is not a symlink; leaving it alone."
      continue
    fi
    ln -s "$src" "$dst"
    log "Linked skill $(basename "$src")"
  done
  # The routing table (one line per skill saying when it applies) is the global
  # CLAUDE.md; same link rules as the skill directories.
  src="$SKILLS_SRC/CLAUDE.md"
  dst="$CC_DIR/CLAUDE.md"
  if [[ -f "$src" ]]; then
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
      :
    elif [[ -L "$dst" ]]; then
      rm "$dst"; ln -s "$src" "$dst"; log "Linked CLAUDE.md"
    elif [[ -e "$dst" ]]; then
      warn "$dst exists and is not a symlink; leaving it alone."
    else
      ln -s "$src" "$dst"; log "Linked CLAUDE.md"
    fi
  fi
fi

# --- settings.json ----------------------------------------------------------
# Defaults are a floor, not an override: anything already in the file wins.
DEFAULTS='{"cleanupPeriodDays":365,"env":{"DISABLE_AUTOUPDATER":"1"}}'

if [[ ! -f "$SETTINGS" ]]; then
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$DEFAULTS" | jq '.' > "$SETTINGS"
  else
    printf '%s\n' "$DEFAULTS" > "$SETTINGS"
  fi
  log "Created settings.json (365-day history, auto-updater off)"
elif command -v jq >/dev/null 2>&1; then
  tmp="$(mktemp)"
  if jq --argjson d "$DEFAULTS" '$d * .' "$SETTINGS" > "$tmp"; then
    mv "$tmp" "$SETTINGS"
    log "Checked settings.json (your own values kept)"
  else
    rm -f "$tmp"
    warn "settings.json is not valid JSON; leaving it untouched."
  fi
else
  warn "jq is not installed; leaving settings.json untouched."
fi

cat <<EOF

Installation complete.

  binary             $(command -v claude)
  CLAUDE_CONFIG_DIR  $CC_DIR
  sessions           $CC_DIR/projects/
  settings           $SETTINGS

Load it into the current shell (new shells are automatic):
  . "$ENV_FILE"

Then:
  claude          start a session; log in on the first run
  claude doctor   confirm the install and settings are healthy

After a rebuild, re-run this script. Your login and history will still be here.
EOF
