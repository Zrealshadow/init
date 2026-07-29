#!/usr/bin/env bash
#
#  init.sh — bring a freshly rebuilt server back to a working state.
#
#  Runs the build scripts in build/. Each one is idempotent, so this is safe to
#  run as often as you like. Everything they produce stays in this directory.
#
#  Which targets run by default is set in init.conf (DEFAULT_TARGETS).
#
#  Usage:
#    bash init.sh              # the default targets from init.conf
#    bash init.sh cc           # Claude Code only  -> build/build.cc.sh
#    bash init.sh vim          # Neovim + LazyVim  -> build/build.vim.sh
#    bash init.sh all          # every target available
#    bash init.sh --list       # show targets and which are default
#
#  Any environment variable the individual scripts accept passes straight
#  through, e.g.  NO_RC=1 bash init.sh
#
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BUILD_DIR="$ROOT_DIR/build"
CONFIG_FILE="${INIT_CONF:-$ROOT_DIR/init.conf}"

log()  { printf '\n\033[1;32m###\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31minit.sh:\033[0m %s\n' "$*" >&2; exit 1; }

# Every build/build.<name>.sh becomes a target called <name>.
available_targets() {
  local s
  for s in "$BUILD_DIR"/build.*.sh; do
    [ -f "$s" ] || continue
    s="${s##*/build.}"
    printf '%s\n' "${s%.sh}"
  done
}

[ -d "$BUILD_DIR" ] || die "missing build directory: $BUILD_DIR"

# Not `mapfile` — that is bash 4+, and this has to run on whatever bash the
# rebuilt server happens to ship.
ALL_TARGETS=()
while IFS= read -r t; do
  ALL_TARGETS+=("$t")
done < <(available_targets)
[ ${#ALL_TARGETS[@]} -gt 0 ] || die "no build scripts found in $BUILD_DIR"

# Config is optional; without it the default is Claude Code alone.
DEFAULT_TARGETS="cc"
if [ -f "$CONFIG_FILE" ]; then
  # shellcheck disable=SC1090
  . "$CONFIG_FILE"
fi

case "${1:-}" in
  -h|--help)
    sed -n '2,/^[^#]/p' "$0" | sed '$d; s/^#\{0,2\} \{0,1\}//'
    exit 0
    ;;
  -l|--list)
    printf 'targets in %s:\n' "$BUILD_DIR"
    for t in "${ALL_TARGETS[@]}"; do
      case " $DEFAULT_TARGETS " in
        *" $t "*) printf '  %-8s build.%s.sh   (default)\n' "$t" "$t" ;;
        *)        printf '  %-8s build.%s.sh\n' "$t" "$t" ;;
      esac
    done
    printf '\ndefault targets come from %s\n' "$CONFIG_FILE"
    exit 0
    ;;
esac

# No arguments means the configured defaults.
if [ $# -gt 0 ]; then
  targets=("$@")
else
  read -r -a targets <<< "$DEFAULT_TARGETS"
  [ ${#targets[@]} -gt 0 ] ||
    die "DEFAULT_TARGETS is empty in $CONFIG_FILE — name a target explicitly"
  log "no target given — using DEFAULT_TARGETS: ${targets[*]}"
fi

# `all` expands to every build script present.
for t in "${targets[@]}"; do
  if [ "$t" = "all" ]; then
    targets=("${ALL_TARGETS[@]}")
    break
  fi
done

# Validate everything before doing any work, so a typo fails fast.
for t in "${targets[@]}"; do
  [ -f "$BUILD_DIR/build.${t}.sh" ] ||
    die "no such target: $t (available: ${ALL_TARGETS[*]}, all)"
done

# `init.sh cc cc`, or `all` alongside a name, should not build anything twice.
deduped=()
for t in "${targets[@]}"; do
  case " ${deduped[*]:-} " in
    *" $t "*) continue ;;
  esac
  deduped+=("$t")
done
targets=("${deduped[@]}")

for t in "${targets[@]}"; do
  log "build.${t}.sh"
  bash "$BUILD_DIR/build.${t}.sh"
done

log "done - open a new shell, or source the env files listed above"