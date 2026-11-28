#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks each table in vocab/ for "version: <value>" and "version_date: <real date>" lines, and every "code: <table>/<value>" line in records/ against the first column of vocab/<table>(.tsv). It does not prove the table is the right one for the purpose.
. "$(dirname "$0")/lib/common.sh"
d=vocab
[ -d "$d" ] || fail "$d is missing"
files=$(record_files "$d")
recs=$(record_files records)
if [ -z "$files" ]; then
  [ -z "$recs" ] || fail "records exist but $d holds no vocabulary table"
  skip "$d holds no table"
fi
for f in $files; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  grep -Eq '^version:[[:space:]]*[^[:space:]]' "$r" || fail "$f has no version value"
  vd=$(sed -n 's/^version_date:[[:space:]]*\([^[:space:]]*\)[[:space:]]*$/\1/p' "$r" | sed -n 1p)
  is_date "$vd" || fail "$f has no valid version_date"
done
for f in $recs; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  sed -n 's/^code:[[:space:]]*\([^[:space:]/][^/]*\)\/\(.*[^[:space:]]\)[[:space:]]*$/\1\t\2/p' "$r" | while IFS="$(printf '\t')" read -r t v; do
    tf=
    for c in "$d/$t" "$d/$t.tsv"; do [ -f "$c" ] && tf=$c && break; done
    [ -n "$tf" ] || { echo "FAIL: $f uses table $t, which is not in $d/"; exit 1; }
    tr=$(resolve_in_repo "$tf") || { echo "FAIL: $tf is not inside the repository"; exit 1; }
    awk -F'\t' -v v="$v" '/^(#|version:|version_date:)/ { next } $1 == v { f = 1 } END { exit !f }' "$tr" || { echo "FAIL: $f value $v is not in table $t"; exit 1; }
  done || exit 1
done
pass "$d"
