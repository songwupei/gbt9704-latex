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

for tex in p0 m2 m3; do
  echo "== $tex =="
  lualatex -interaction=nonstopmode -halt-on-error -file-line-error \
    -output-directory="$BUILD" "$HERE/$tex.tex" >"$BUILD/$tex.stdout" 2>&1 || {
      echo "FAIL: $tex compile"; tail -60 "$BUILD/$tex.stdout"; exit 1;
    }
  [ -f "$BUILD/$tex.pdf" ] || { echo "FAIL: $tex.pdf missing"; exit 1; }
done

grep -q 'GBT3-CONTENTSNAME=目录' "$BUILD/p0.log" || { echo 'FAIL: contentsname'; exit 1; }
grep -q 'GBT3-FIGURENAME=图' "$BUILD/p0.log" || { echo 'FAIL: figurename'; exit 1; }
grep -q 'GBT3-TABLENAME=表' "$BUILD/p0.log" || { echo 'FAIL: tablename'; exit 1; }
if grep -qE 'xcolor Error|Command \\st undefined|Command \\ul undefined' "$BUILD/p0.log"; then
  echo 'FAIL: P0 regression error'; exit 1
fi

pages=$(pdfinfo "$BUILD/m2.pdf" | awk '/^Pages:/ {print $2}')
[ "$pages" = "2" ] || { echo "FAIL: m2 pages=$pages"; exit 1; }
pdftotext "$BUILD/m2.pdf" - | grep -q '抄送' || { echo 'FAIL: m2 backmatter'; exit 1; }
pdftotext "$BUILD/m2.pdf" - | grep -q '印发' || { echo 'FAIL: m2 print-date'; exit 1; }
if grep -q 'Overfull' "$BUILD/m2.stdout"; then
  echo 'FAIL: m2 overfull'; grep -A2 'Overfull' "$BUILD/m2.stdout"; exit 1
fi
pages=$(pdfinfo "$BUILD/m3.pdf" | awk '/^Pages:/ {print $2}')
[ "$pages" = "1" ] || { echo "FAIL: m3 pages=$pages"; exit 1; }
for t in 教育部 财政部 科学技术部 文化和旅游部; do
  pdftotext "$BUILD/m3.pdf" - | grep -q "$t" || { echo "FAIL: m3 missing $t"; exit 1; }
done
if grep -q 'seal=true not implemented' "$BUILD/m3.log"; then
  echo 'FAIL: seal=true still falls back'; exit 1
fi
if grep -q 'Overfull' "$BUILD/m3.stdout"; then
  echo 'FAIL: m3 overfull'; grep -A2 'Overfull' "$BUILD/m3.stdout"; exit 1
fi

echo "PASS: 0.3 M1 + M2 + M3 (fandol; 5-org 3+2 sealed layout)"
