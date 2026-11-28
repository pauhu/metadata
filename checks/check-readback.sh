#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks readback.log records: every file in records/ needs a MATCH row and no row may be MISMATCH or anything else. An empty log fails when records exist. It reads the log; it does not fetch the served copy.
# Line format (tab separated): <UTC time>  <record path>  MATCH|MISMATCH  <sha256 of the local record compared>
# The latest MATCH row for a record must carry its current sha256; otherwise the evidence is stale and fails.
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
for r in $recs; do rr=$(resolve_in_repo "$r") || fail "$r is not a file inside the repository"; printf '%s\t%s\n' "$r" "$(sha256_of "$rr")" >> "$rl"; done
awk -F'\t' "$AWK_FUNCS"'
FILENAME == ARGV[1] { want[$1] = $2; next }
/^#/ || /^[ \t\r]*$/ { next }
{ r = $3; sub(/\r$/, "", r)
  if (NF != 4 || !ists($1) || !nb($2) || r !~ /^(MATCH|MISMATCH)$/ || !ishash($4)) { printf "FAIL: %s line %d is not <UTC time> <record> MATCH|MISMATCH <sha256>\n", FILENAME, FNR; bad = 1; exit 1 }
  if (r == "MISMATCH") { printf "FAIL: %s line %d reports a mismatch for %s\n", FILENAME, FNR, trim($2); bad = 1; exit 1 }
  ok[trim($2)] = $4 }
END { if (bad) exit 1; for (p in want) if (!(p in ok)) { printf "FAIL: record %s has no MATCH row in %s\n", p, FILENAME; bad = 1; exit 1 }
  else if (ok[p] != want[p]) { printf "FAIL: record %s changed since its MATCH row (stale hash) in %s\n", p, FILENAME; bad = 1; exit 1 } }' "$rl" "$f" || exit 1
pass "$f"
