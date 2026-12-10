#!/bin/sh
# Runs Lake's built-in comparator (Lean v4.36.0) on each case. Needs elan and bubblewrap.
set -u
cd "$(dirname "$0")"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

# case <title> <dir> [<sed script applied to Challenge.lean and Solution.lean>]
case_() {
  echo "=== $1 ==="
  if [ $# -ge 3 ]; then
    rm -rf "$tmp/c"; mkdir "$tmp/c"
    cp "$2"/lakefile.toml "$2"/lake-manifest.json "$2"/lean-toolchain "$2"/comparator.json "$tmp/c"
    for f in Challenge Solution; do sed "$3" "$2/$f.lean" > "$tmp/c/$f.lean"; done
    (cd "$tmp/c" && lake comparator); echo "exit code: $?"
  else
    (cd "$2" && lake comparator); echo "exit code: $?"
  fi
}

case_ "1. partial def: different bodies" partial
case_ "1b. control: 'partial def' -> 'def'" partial 's/^partial def/def/'
case_ "2. opaque + implemented_by: different implementations" opaque
case_ "2b. control: implementation as the opaque's value" opaque \
  's/^@\[implemented_by isSafeImpl\] opaque isSafe : List String → Bool$/opaque isSafe : List String → Bool := isSafeImpl/'
case_ "3. extern: different C symbols" extern
