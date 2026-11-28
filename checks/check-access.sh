#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks distributions.log records: every "access_url:" value in records/ needs an OK row and no row may be FAIL. An empty log fails when records name an access URL. It reads the log; it does not request any URL and does not prove the file behind a URL is the one described.
# Line format (tab separated): <UTC time>  <access URL>  OK|FAIL  [bytes]
. "$(dirname "$0")/lib/common.sh"
f=distributions.log
[ -f "$f" ] || fail "$f is missing"
ul=$(mktemp) || exit 1
trap 'rm -f "$ul"' EXIT
for r in $(record_files records); do
  rr=$(resolve_in_repo "$r") || fail "$r is not a file inside the repository"
  sed -n 's/^access_url:[[:space:]]*\([^[:space:]].*[^[:space:]]\)[[:space:]]*$/\1/p; s/^access_url:[[:space:]]*\([^[:space:]]\)$/\1/p' "$rr" >> "$ul"
done
n=$(log_lines "$f")
if [ "$n" -eq 0 ]; then
  [ ! -s "$ul" ] || fail "$f is empty but records name access URLs"
  skip "$f has no records and no record names an access URL"
fi
awk -F'\t' "$AWK_FUNCS"'
FILENAME == ARGV[1] { want[$0] = 1; next }
/^#/ || /^[ \t\r]*$/ { next }
{ r = $3; sub(/\r$/, "", r)
  if (NF < 3 || !ists($1) || !nb($2) || r !~ /^(OK|FAIL)$/) { printf "FAIL: %s line %d is not <UTC time> <url> OK|FAIL\n", FILENAME, FNR; bad = 1; exit 1 }
  if (r == "FAIL") { printf "FAIL: %s line %d reports a failed access for %s\n", FILENAME, FNR, trim($2); bad = 1; exit 1 }
  ok[trim($2)] = 1 }
END { if (bad) exit 1; for (u in want) if (!(u in ok)) { printf "FAIL: access URL %s has no OK row in %s\n", u, FILENAME; bad = 1; exit 1 } }' "$ul" "$f" || exit 1
pass "$f"
