# Shared helpers for the check scripts. Sourced, never run on its own:
#   . "$(dirname "$0")/lib/common.sh"
# Copyright 2026 Pauhu Ltd, Apache-2.0.
ROOT=$(cd "$(dirname "$0")/.." && pwd -P) || exit 1
cd "$ROOT" || exit 1
# Filenames may hold spaces: split only on newlines and never glob-expand.
IFS='
'
set -f
fail() { echo "FAIL: $*"; exit 1; }
skip() { echo "SKIP: $*"; exit 0; }
pass() { echo "PASS: $*"; exit 0; }
NOW=$(date -u +%Y-%m-%dT%H:%M:%SZ)
# Awk helpers: calendar-valid dates and timestamps, 64 lowercase hex, non-blank.
AWK_FUNCS='
function isdate(s,  y, m, d, x) {
  if (s !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) return 0
  y = substr(s, 1, 4) + 0; m = substr(s, 6, 2) + 0; d = substr(s, 9, 2) + 0
  if (m < 1 || m > 12) return 0
  x = substr("312831303130313130313031", 2 * m - 1, 2) + 0
  if (m == 2 && ((y % 4 == 0 && y % 100 != 0) || y % 400 == 0)) x = 29
  return (d >= 1 && d <= x)
}
function ists(s) {
  if (s !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z$/) return 0
  if (!isdate(substr(s, 1, 10))) return 0
  return (substr(s, 12, 2) + 0 < 24 && substr(s, 15, 2) + 0 < 60 && substr(s, 18, 2) + 0 < 60)
}
function ishash(s) { return (length(s) == 64 && s ~ /^[0-9a-f]+$/) }
function trim(s) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", s); return s }
function nb(s) { return (s ~ /[^ \t\r]/) }
'
is_date() { awk "$AWK_FUNCS"'BEGIN { exit !isdate(ARGV[1]) }' "$1"; }
is_hash() { awk "$AWK_FUNCS"'BEGIN { exit !ishash(ARGV[1]) }' "$1"; }
sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  else shasum -a 256 "$1" | awk '{print $1}'; fi
}
# resolve_in_repo PATH: print the real path when it is an existing regular file
# inside the repository after symlinks are resolved; fail otherwise.
resolve_in_repo() {
  _p=$1
  if command -v realpath >/dev/null 2>&1; then _r=$(realpath -e -- "$_p" 2>/dev/null) || return 1
  else
    [ ! -L "$_p" ] || return 1
    _d=$(cd "$(dirname -- "$_p")" 2>/dev/null && pwd -P) || return 1
    _r="$_d/$(basename -- "$_p")"
  fi
  [ -f "$_r" ] || return 1
  case $_r in "$ROOT"/*) printf '%s\n' "$_r" ;; *) return 1 ;; esac
}
# record_files DIR: print each non-placeholder file under DIR (symlinks included,
# so a link that leaves the repository is seen and rejected by the caller).
record_files() {
  [ -d "$1" ] || return 0
  find "$1" \( -type f -o -type l \) ! -name .gitkeep | sort
}
# need_records DIR: fail when DIR is missing; skip when it holds no record.
count_records() { record_files "$1" | wc -l | tr -d ' '; }
# data_rows FILE: number of non-blank, non-comment lines after the header line.
data_rows() { [ -f "$1" ] || { echo 0; return; }; awk '/^#/ || /^[ \t\r]*$/ { next } { n++ } END { print (n > 1 ? n - 1 : 0) }' "$1"; }
# log_lines FILE: number of non-blank, non-comment lines.
log_lines() { [ -f "$1" ] || { echo 0; return; }; awk '/^#/ || /^[ \t\r]*$/ { next } { n++ } END { print n + 0 }' "$1"; }
