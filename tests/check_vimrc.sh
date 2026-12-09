#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
VIMRC="$ROOT_DIR/.vimrc"
PROFILES="$ROOT_DIR/vim/profiles.toml"

fail() {
  printf 'fail: %s\n' "$1" >&2
  exit 1
}

require_line() {
  local pattern="$1"
  grep -Fq -- "$pattern" "$VIMRC" || fail "missing vimrc line: $pattern"
}

[[ -f "$VIMRC" ]] || fail "missing .vimrc"
[[ -f "$PROFILES" ]] || fail "missing profiles.toml"

require_line "set number"
require_line "set relativenumber"
require_line "set expandtab"
require_line "set shiftwidth=2"
require_line "filetype plugin indent on"
require_line "autocmd BufWritePre * call StripTrailingWhitespace()"

python3 - "$PROFILES" <<'PY'
import sys
import tomllib

path = sys.argv[1]
with open(path, "rb") as handle:
    data = tomllib.load(handle)

for name in ("default", "python", "go"):
    if name not in data:
        raise SystemExit(f"missing profile: {name}")
    profile = data[name]
    if not isinstance(profile.get("tabstop"), int):
        raise SystemExit(f"bad tabstop: {name}")
    if not isinstance(profile.get("expandtab"), bool):
        raise SystemExit(f"bad expandtab: {name}")
PY

printf 'vimrc checks passed\n'
