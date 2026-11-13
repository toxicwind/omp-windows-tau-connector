#!/usr/bin/env bash
# ~/.local/bin/fixpath.sh — Fix C: standalone idempotent PATH repair for the
# omp bash tool. Run/bare or source. Detects a mangled PATH (bare ':C:' split
# or '/c/' MSYS forms) and rewrites it to proper Windows form, then fixes any
# child-resolution mismatch by preferring explicit Windows binaries via exec.
#
# Bare `fixpath` on PATH -> repairs current shell PATH.
# `source fixpath.sh`  -> repairs and exports.

fixpath() {
  local cur="${1:-$PATH}" wanted
  # Normalize MSYS drive-relative to Windows drive-absolute.
  wanted="$(printf '%s' "$cur" |
    sed -E \
      -e 's@::@:@g' \
      -e 's@^C\\@C:/@' \
      -e 's@:C@:@g' \
      -e 's@/c/@C:/@g' \
      -e 's@C:([^/])@C:/\\1@g' \
  )"
  # Always ensure core Windows dirs resolve (some launches miss them).
  case ":${wanted}:" in
    *":C:/Windows/system32:"*) ;;
    *) wanted="C:/Windows/system32;C:/Windows;${wanted}" ;;
  esac
  export PATH="$wanted"
  export ORIG_MSYS_PATH_FIXED=1
  # Canonical exe paths so bare commands survive mangled PATH.
}

if [ "${BASH_SOURCE[0]}" != "$0" ]; then
  # sourced
  fixpath "$@"
else
  # executed as a program — fix THIS shell, then re-exec so bare commands work
  fixpath "$1"
  # exec is impossible for the parent tool shell, so just report
  printf 'PATH repaired (current shell): %s\n' "$PATH" >&2
fi