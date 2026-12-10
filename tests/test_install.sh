#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

HOME_DIR="$TMP_DIR/home"
mkdir -p "$HOME_DIR"

fail() {
  printf 'fail: %s\n' "$1" >&2
  exit 1
}

HOME="$HOME_DIR" "$ROOT_DIR/install.sh" --dry-run --profile python > "$TMP_DIR/dry.out"
[[ ! -e "$HOME_DIR/.vimrc" ]] || fail "dry run wrote .vimrc"
grep -Fq "profile: python" "$TMP_DIR/dry.out" || fail "dry run missing profile"
grep -Fq "install $HOME_DIR/.vimrc" "$TMP_DIR/dry.out" || fail "dry run missing install"

HOME="$HOME_DIR" "$ROOT_DIR/install.sh" --profile python > "$TMP_DIR/install.out"
[[ -f "$HOME_DIR/.vimrc" ]] || fail "missing installed .vimrc"
[[ "$(cat "$HOME_DIR/.vim/profile")" == "python" ]] || fail "wrong profile marker"
grep -Fq "set number" "$HOME_DIR/.vimrc" || fail "installed vimrc incomplete"

HOME="$HOME_DIR" "$ROOT_DIR/install.sh" --profile go > "$TMP_DIR/second.out"
[[ "$(cat "$HOME_DIR/.vim/profile")" == "go" ]] || fail "profile marker not updated"
if find "$HOME_DIR" -maxdepth 1 -name '.vimrc.bak.*' -print -quit | grep -q .; then
  fail "unexpected backup for unchanged vimrc"
fi

printf 'installer checks passed\n'
