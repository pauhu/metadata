#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves readback.log reports no mismatch. Does not prove the file was correct when written.
cd "$(dirname "$0")/.." || exit 1
f=readback.log
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
if grep -E 'MISMATCH|FAIL' "$f" >/dev/null; then echo "FAIL: $f has a failing line"; exit 1; fi
echo "PASS: $f"
