#!/usr/bin/env bash
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(CDPATH= cd -- "$HERE/../.." && pwd)
BUILD="$HERE/build"
CACHE="$HERE/.texmf-var"
rm -rf "$BUILD" "$CACHE"
mkdir -p "$BUILD" "$CACHE"
export TEXMFVAR="$CACHE"
export TEXMFCACHE="$CACHE"
export TEXINPUTS="$ROOT/gbt9704//:"

lualatex -interaction=nonstopmode -halt-on-error -file-line-error \
  -output-directory="$BUILD" "$HERE/p0.tex" >"$BUILD/p0.stdout" 2>&1 || {
    echo "FAIL: p0 compile"; tail -60 "$BUILD/p0.stdout"; exit 1;
  }
[ -f "$BUILD/p0.pdf" ] || { echo "FAIL: p0.pdf missing"; exit 1; }
grep -q 'GBT3-CONTENTSNAME=目录' "$BUILD/p0.log" || { echo 'FAIL: contentsname'; exit 1; }
grep -q 'GBT3-FIGURENAME=图' "$BUILD/p0.log" || { echo 'FAIL: figurename'; exit 1; }
grep -q 'GBT3-TABLENAME=表' "$BUILD/p0.log" || { echo 'FAIL: tablename'; exit 1; }
if grep -qE 'xcolor Error|Command \\st undefined|Command \\ul undefined' "$BUILD/p0.log"; then
  echo 'FAIL: P0 regression error'; grep -nE 'xcolor Error|Command \\st undefined|Command \\ul undefined' "$BUILD/p0.log"; exit 1
fi
echo "PASS: 0.3 M1 (fandol, names, color/def)"
