# minimal-vimrc

A small Vim configuration for line numbers, predictable indentation, and
quick search. The installer copies one .vimrc and records a profile name;
there are no plugins and no network calls.

## Quick start

```sh
git clone https://github.com/imoha10-84/minimal-vimrc.git
cd minimal-vimrc
./install.sh --profile default
```

Sample output:

```text
profile: default
backup /home/me/.vimrc -> /home/me/.vimrc.bak.20240517120000
install /home/me/.vimrc
create /home/me/.vim/backup
create /home/me/.vim/swap
create /home/me/.vim/undo
write /home/me/.vim/profile
done
```

Run the checks without touching $HOME:

```sh
./install.sh --dry-run --profile python
./tests/check_vimrc.sh
./tests/test_install.sh
```

## What it sets

- `number` and `relativenumber` for line numbers.
- Two-space tabs by default; Python uses four and Go keeps tabs.
- `autoindent`, `smartindent`, and `breakindent` for wrapped lines.
- `ignorecase` with `smartcase`, plus `incsearch` and `hlsearch`.
- Trailing whitespace is stripped before every write.
- Backup, swap, and undo files live under `~/.vim`.

## Profiles

Profiles live in `vim/profiles.toml`. The installer validates the name and
writes it to `~/.vim/profile`; the vimrc keeps the built-in defaults.

| Profile | Tabstop | Expand tab |
| --- | --- | --- |
| default | 2 | yes |
| python | 4 | yes |
| go | 4 | no |

## Install options

| Flag | Effect |
| --- | --- |
| `--profile NAME` | Select a profile from `vim/profiles.toml`. |
| `--dry-run` | Print actions without writing files. |
| `--list-profiles` | Print available profile names. |
| `--help` | Show usage. |

Exit codes: `0` success, `1` missing file or bad profile, `2` bad usage.

## Project layout

```text
.vimrc
install.sh
vim/profiles.toml
tests/check_vimrc.sh
tests/test_install.sh
```

## Tests

The checks use Bash, coreutils, and Python's `tomllib` to validate the TOML.
They do not need Vim installed.

## Limits

This is a starter vimrc, not a plugin manager. It does not install packages,
change shell settings, or edit files outside `$HOME`. Review `.vimrc` before
copying it into a shared account.
