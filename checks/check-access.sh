#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks distributions.log records: every "access_url:" value in every record in records/ needs its own OK row (keyed by URL, record path and record sha256; one OK row never covers another record naming the same URL) and no row may be FAIL. An empty log fails when records name an access URL. It reads the log; it does not request any URL and does not prove the file behind a URL is the one described.
# Line format (tab separated): <UTC time>  <access URL>  OK|FAIL  <record path>  <sha256 of that record as checked>
# The record must name the URL and its current sha256 must match the row; otherwise the evidence is stale and fails.
. "$(dirname "$0")/lib/common.sh"
f=distributions.log
[ -f "$f" ] || fail "$f is missing"
ul=$(mktemp) || exit 1
trap 'rm -f "$ul"' EXIT
for r in $(record_files records); do
  rr=$(resolve_in_repo "$r") || fail "$r is not a file inside the repository"
  rh=$(sha256_of "$rr")
  sed -n 's/^access_url:[[:space:]]*\([^[:space:]].*[^[:space:]]\)[[:space:]]*$/\1/p; s/^access_url:[[:space:]]*\([^[:space:]]\)$/\1/p' "$rr" | while IFS= read -r u; do printf '%s\t%s\t%s\n' "$u" "$r" "$rh"; done >> "$ul"
done
n=$(log_lines "$f")
if [ "$n" -eq 0 ]; then
  [ ! -s "$ul" ] || fail "$f is empty but records name access URLs"
  skip "$f has no records and no record names an access URL"
fi
awk -F'\t' "$AWK_FUNCS"'
FILENAME == ARGV[1] { want[$1 SUBSEP $2] = 1; wp[$1 SUBSEP $2] = $3; next }
/^#/ || /^[ \t\r]*$/ { next }
{ r = $3; sub(/\r$/, "", r)
  if (NF != 5 || !ists($1) || !nb($2) || r !~ /^(OK|FAIL)$/ || !nb($4) || !ishash($5)) { printf "FAIL: %s line %d is not <UTC time> <url> OK|FAIL <record> <sha256>\n", FILENAME, FNR; bad = 1; exit 1 }
  if (r == "FAIL") { printf "FAIL: %s line %d reports a failed access for %s\n", FILENAME, FNR, trim($2); bad = 1; exit 1 }
  if (!((trim($2) SUBSEP $4) in wp)) { printf "FAIL: %s line %d: record %s does not name %s\n", FILENAME, FNR, $4, trim($2); bad = 1; exit 1 }
  if (wp[trim($2) SUBSEP $4] != $5) { printf "FAIL: %s line %d is stale: record %s changed since the check\n", FILENAME, FNR, $4; bad = 1; exit 1 }
  ok[trim($2) SUBSEP $4] = 1 }
END { if (bad) exit 1; for (k in want) if (!(k in ok)) { split(k, q, SUBSEP); printf "FAIL: access URL %s in record %s has no OK row for that record in %s\n", q[1], q[2], FILENAME; bad = 1; exit 1 } }' "$ul" "$f" || exit 1
pass "$f"
