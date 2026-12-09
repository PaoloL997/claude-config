#!/usr/bin/env bash
#
# Link the portable Claude Code config in this repo into ~/.claude.
#
# Usage: ./install.sh [--dry-run]
#
# Idempotent: items already linked to this repo are left alone. Anything else
# found at a target path is moved to ~/.claude/backups-claude-config/<timestamp>/
# before the symlink is created. Linux and macOS only.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
BACKUP_DIR="$CLAUDE_DIR/backups-claude-config/$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0

# Items linked as a whole, relative to the repo root and to ~/.claude.
WHOLE_ITEMS=(CLAUDE.md settings.json rules agents)

# Print the usage text.
#
# Args: none.
# Returns: 0.
usage() {
  sed -n '3,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

# Print an error message and exit.
#
# Args:
#   $1: Message to print on stderr.
#   $2: Exit code (default 1).
die() {
  echo "error: $1" >&2
  exit "${2:-1}"
}

# Run a command, or only print it in dry-run mode.
#
# Args:
#   $@: The command and its arguments.
run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "  [dry-run] $*"
  else
    "$@"
  fi
}

# Stop unless the system is Linux or macOS, where `ln -s` makes real symlinks.
#
# Raises: exits 1 on any other system (e.g. Git Bash on Windows, where
#   `ln -s` silently copies files instead).
check_platform() {
  case "$(uname -s)" in
    Linux | Darwin) ;;
    *) die "unsupported system '$(uname -s)': install.sh supports Linux and macOS only" ;;
  esac
}

# Move an existing target into the backup folder, keeping its relative path.
#
# Args:
#   $1: Path relative to ~/.claude (e.g. skills/feature).
backup() {
  local rel="$1"
  local dest="$CLAUDE_DIR/$rel"
  local saved="$BACKUP_DIR/$rel"
  if [ -f "$dest" ] && [ ! -L "$dest" ] && ! cmp -s "$dest" "$REPO_DIR/$rel"; then
    echo "  note: local $rel differs from the repo copy; merge it from $saved if needed"
  fi
  echo "  backup: $dest -> $saved"
  run mkdir -p "$(dirname "$saved")"
  run mv "$dest" "$saved"
}

# Make ~/.claude/<rel> a symlink to <repo>/<rel>, backing up what was there.
#
# Args:
#   $1: Path relative to both the repo root and ~/.claude.
link_item() {
  local rel="$1"
  local src="$REPO_DIR/$rel"
  local dest="$CLAUDE_DIR/$rel"

  [ -e "$src" ] || die "missing in repo: $src"

  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok      $rel (already linked)"
    return 0
  fi

  echo "link    $rel"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    backup "$rel"
  fi
  run mkdir -p "$(dirname "$dest")"
  run ln -s "$src" "$dest"
}

# Parse the command-line arguments.
#
# Args:
#   $@: The script arguments.
# Raises: exits 2 on an unknown argument.
parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --dry-run) DRY_RUN=1 ;;
      -h | --help) usage; exit 0 ;;
      *) usage >&2; die "unknown argument: $1" 2 ;;
    esac
    shift
  done
}

# Link every portable item: whole files and folders first, then each skill
# folder on its own, so ~/.claude/skills/synced (managed by Claude Code from
# the claude.ai account) stays out of the repo.
#
# Args:
#   $@: The script arguments.
main() {
  parse_args "$@"
  check_platform
  echo "repo:   $REPO_DIR"
  echo "target: $CLAUDE_DIR"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "mode:   dry-run (nothing is changed)"
  fi

  local item skill
  for item in "${WHOLE_ITEMS[@]}"; do
    link_item "$item"
  done

  shopt -s nullglob
  for skill in "$REPO_DIR"/skills/*/; do
    link_item "skills/$(basename "$skill")"
  done
  echo "done."
}

main "$@"
