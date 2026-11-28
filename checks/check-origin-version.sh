#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Parses "key: value" lines in each record in records/: profile_version, origin_version and retrieved_at (UTC, real, not in the future) must be present; modified must be a real date, or empty with "modified_status: not given by origin". Records in a format without such lines fail. It does not prove the origin is current or complete.
. "$(dirname "$0")/lib/common.sh"
d=records
[ -d "$d" ] || fail "$d is missing"
files=$(record_files "$d")
[ -n "$files" ] || skip "$d holds no record"
for f in $files; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  awk -v NOW="$NOW" "$AWK_FUNCS"'
  function val(k,   v) { v = $0; sub("^" k ":[ \t]*", "", v); return trim(v) }
  /^[ \t]*#/ { next }
  /^profile_version:/ { pv = val("profile_version") }
  /^origin_version:/ { ov = val("origin_version") }
  /^retrieved_at:/ { ra = val("retrieved_at") }
  /^modified:/ { md = val("modified"); hm = 1 }
  /^modified_status:/ { ms = val("modified_status") }
  END {
    if (!nb(pv)) { printf "FAIL: %s has no profile_version\n", FILENAME; exit 1 }
    if (!nb(ov)) { printf "FAIL: %s has no origin_version\n", FILENAME; exit 1 }
    if (!ists(ra)) { printf "FAIL: %s has no valid retrieved_at (YYYY-MM-DDTHH:MM:SSZ)\n", FILENAME; exit 1 }
    if (ra > NOW) { printf "FAIL: %s retrieved_at is in the future\n", FILENAME; exit 1 }
    if (!hm) { printf "FAIL: %s has no modified line\n", FILENAME; exit 1 }
    if (nb(md)) { if (!isdate(md)) { printf "FAIL: %s modified is not a real date\n", FILENAME; exit 1 } }
    else if (ms != "not given by origin") { printf "FAIL: %s has an empty modified and no status \"not given by origin\"\n", FILENAME; exit 1 }
  }' "$r" || exit 1
done
pass "$d (record fields parsed)"
