#!/bin/sh
# Installs US-Czech.keylayout for the current user, then lists every key and
# dead-key sequence where it types something different from Apple's U.S. layout.
# Run it after editing the layout to see exactly what your edit changed.
set -eu

repo="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

"$repo/install.sh" >/dev/null

swiftc -O "$repo/tools/dump_layout.swift" -o "$work/dump_layout"
"$work/dump_layout" com.apple.keylayout.US >"$work/us.txt" 2>/dev/null
if ! "$work/dump_layout" "$HOME/Library/Keyboard Layouts/US-Czech.keylayout" >"$work/us-czech.txt" 2>"$work/errors.txt"; then
    echo "macOS could not load the layout:" >&2
    grep -E "uchr|not found|no layout" "$work/errors.txt" >&2 || cat "$work/errors.txt" >&2
    exit 1
fi
python3 "$repo/tools/compare.py" "$work/us.txt" "$work/us-czech.txt"
