#!/bin/sh
# Runs Lake's built-in comparator (Lean v4.36.0) twice. Needs elan and bubblewrap.
set -u
cd "$(dirname "$0")"

echo "=== 1. partial def: different bodies ==="
lake comparator; echo "exit code: $?"

echo "=== 2. same files, 'partial def' -> 'def' ==="
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cp lakefile.toml lake-manifest.json lean-toolchain comparator.json "$tmp"
for f in Challenge Solution; do sed 's/^partial def/def/' $f.lean > "$tmp/$f.lean"; done
(cd "$tmp" && lake comparator); echo "exit code: $?"
