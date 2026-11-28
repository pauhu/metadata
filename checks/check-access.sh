#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves distributions.log reports no failed access or size check. Does not prove the file behind a URL is the one described.
cd "$(dirname "$0")/.." || exit 1
f=distributions.log
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
if grep -E 'FAIL' "$f" >/dev/null; then echo "FAIL: $f has a failing line"; exit 1; fi
echo "PASS: $f"
