#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves validation.log reports no violation. Does not prove the values are true.
cd "$(dirname "$0")/.." || exit 1
f=validation.log
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
if grep -E 'FAIL|Violation' "$f" >/dev/null; then echo "FAIL: $f has a failing line"; exit 1; fi
echo "PASS: $f"
