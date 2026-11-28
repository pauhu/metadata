#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks readback.log records: every file in records/ needs a MATCH row and no row may be MISMATCH or anything else. An empty log fails when records exist. It reads the log; it does not fetch the served copy.
# Line format (tab separated): <UTC time>  <record path>  MATCH|MISMATCH
. "$(dirname "$0")/lib/common.sh"
f=readback.log
[ -f "$f" ] || fail "$f is missing"
recs=$(record_files records)
n=$(log_lines "$f")
if [ "$n" -eq 0 ]; then
  [ -z "$recs" ] || fail "$f is empty but records/ holds files"
  skip "$f has no records and records/ holds no file"
fi
rl=$(mktemp) || exit 1
trap 'rm -f "$rl"' EXIT
for r in $recs; do printf '%s\n' "$r" >> "$rl"; done
awk -F'\t' "$AWK_FUNCS"'
FILENAME == ARGV[1] { want[$0] = 1; next }
/^#/ || /^[ \t\r]*$/ { next }
{ r = $3; sub(/\r$/, "", r)
  if (NF != 3 || !ists($1) || !nb($2) || r !~ /^(MATCH|MISMATCH)$/) { printf "FAIL: %s line %d is not <UTC time> <record> MATCH|MISMATCH\n", FILENAME, FNR; bad = 1; exit 1 }
  if (r == "MISMATCH") { printf "FAIL: %s line %d reports a mismatch for %s\n", FILENAME, FNR, trim($2); bad = 1; exit 1 }
  ok[trim($2)] = 1 }
END { if (bad) exit 1; for (p in want) if (!(p in ok)) { printf "FAIL: record %s has no MATCH row in %s\n", p, FILENAME; bad = 1; exit 1 } }' "$rl" "$f" || exit 1
pass "$f"
