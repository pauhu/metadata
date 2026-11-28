#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves each record carries an origin version or the status 'not given by origin'. Does not prove the origin is current.
cd "$(dirname "$0")/.." || exit 1
d=records
for p in 'origin version|origin_version|not given by origin'; do
[ -d "$d" ] || { echo "FAIL: $d is missing"; exit 1; }
  find "$d" -type f ! -name .gitkeep | while IFS= read -r f; do
    grep -qE "$p" "$f" || { echo "FAIL: $f does not match $p"; exit 1; }
  done || exit 1
done
echo "PASS: $d"
