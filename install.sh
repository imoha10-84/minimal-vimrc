#!/usr/bin/env bash
set -euo pipefail

: "${HOME:?HOME is not set}"

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
SOURCE_VIMRC="$ROOT_DIR/.vimrc"
PROFILES_FILE="$ROOT_DIR/vim/profiles.toml"
TARGET_DIR="$HOME/.vim"
TARGET_VIMRC="$HOME/.vimrc"
PROFILE_MARKER="$TARGET_DIR/profile"
DRY_RUN=0
PROFILE=default

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--profile NAME] [--dry-run] [--list-profiles]

Install a single .vimrc into $HOME and create the backup, swap, and undo
directories under ~/.vim.
USAGE
}

die() {
  printf 'error: %s\n' "$1" >&2
  exit "${2:-1}"
}

list_profiles() {
  [[ -f "$PROFILES_FILE" ]] || die "missing $PROFILES_FILE"
  awk -F'[][]' '/^\[[^]]+\]$/ { print $2 }' "$PROFILES_FILE"
}

profile_exists() {
  local wanted="$1"
  awk -v wanted="$wanted" -F'[][]' '
    /^\[[^]]+\]$/ { if ($2 == wanted) found = 1 }
    END { exit found ? 0 : 1 }
  ' "$PROFILES_FILE"
}

backup_existing() {
  local backup
  if [[ -L "$TARGET_VIMRC" ]]; then
    if [[ "$(readlink "$TARGET_VIMRC")" == "$SOURCE_VIMRC" ]]; then
      return 0
    fi
    backup="${TARGET_VIMRC}.bak.$(date +%Y%m%d%H%M%S)"
    if [[ "$DRY_RUN" == "1" ]]; then
      printf 'backup %s -> %s\n' "$TARGET_VIMRC" "$backup"
    else
      mv "$TARGET_VIMRC" "$backup"
      printf 'backup %s -> %s\n' "$TARGET_VIMRC" "$backup"
    fi
    return 0
  fi
  if [[ -f "$TARGET_VIMRC" ]] && ! cmp -s "$SOURCE_VIMRC" "$TARGET_VIMRC"; then
    backup="${TARGET_VIMRC}.bak.$(date +%Y%m%d%H%M%S)"
    if [[ "$DRY_RUN" == "1" ]]; then
      printf 'backup %s -> %s\n' "$TARGET_VIMRC" "$backup"
    else
      cp -p "$TARGET_VIMRC" "$backup"
      printf 'backup %s -> %s\n' "$TARGET_VIMRC" "$backup"
    fi
  fi
}

prepare_dirs() {
  local dir
  for dir in "$TARGET_DIR/backup" "$TARGET_DIR/swap" "$TARGET_DIR/undo"; do
    if [[ "$DRY_RUN" == "1" ]]; then
      printf 'create %s\n' "$dir"
    else
      mkdir -p "$dir"
      printf 'create %s\n' "$dir"
    fi
  done
}

write_profile() {
  if [[ "$DRY_RUN" == "1" ]]; then
    printf 'write %s (%s)\n' "$PROFILE_MARKER" "$PROFILE"
  else
    printf '%s\n' "$PROFILE" > "$PROFILE_MARKER"
    printf 'write %s (%s)\n' "$PROFILE_MARKER" "$PROFILE"
  fi
}

while (($# > 0)); do
  case "$1" in
    --profile)
      [[ $# -ge 2 ]] || die "missing value for --profile" 2
      PROFILE="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --list-profiles)
      list_profiles
      exit 0
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown argument: $1" 2
      ;;
  esac
done

[[ -f "$SOURCE_VIMRC" ]] || die "missing $SOURCE_VIMRC"
[[ -f "$PROFILES_FILE" ]] || die "missing $PROFILES_FILE"
profile_exists "$PROFILE" || die "unknown profile: $PROFILE"

printf 'profile: %s\n' "$PROFILE"
backup_existing
prepare_dirs
if [[ "$DRY_RUN" == "1" ]]; then
  printf 'install %s\n' "$TARGET_VIMRC"
else
  cp "$SOURCE_VIMRC" "$TARGET_VIMRC"
  printf 'install %s\n' "$TARGET_VIMRC"
fi
write_profile
printf 'done\n'
