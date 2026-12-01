#!/usr/bin/env bash
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(CDPATH= cd -- "$HERE/../.." && pwd)
BUILD="$HERE/build"
CACHE="$HERE/.texmf-var"
XDG="$HERE/.config"
XDGC="$HERE/.cache"

rm -rf "$BUILD" "$CACHE" "$XDG" "$XDGC"
mkdir -p "$BUILD" "$CACHE" "$XDG/fontconfig" "$XDGC/fontconfig"

ZH_FONTS="$HOME/NutstoreFiles/fonts/office/zhfonts"
if [ -d "$ZH_FONTS" ]; then
  cat > "$XDG/fontconfig/fonts.conf" <<XML
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig>
  <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
  <dir>$ZH_FONTS</dir>
  <cachedir>$XDGC/fontconfig</cachedir>
</fontconfig>
XML
  export XDG_CONFIG_HOME="$XDG"
  export XDG_CACHE_HOME="$XDGC"
  export FONTCONFIG_FILE="$XDG/fontconfig/fonts.conf"
fi

export TEXMFVAR="$CACHE"
export TEXMFCACHE="$CACHE"
HYPERREF_DIR=$(dirname "$(kpsewhich hyperref.sty)")
export TEXINPUTS="$ROOT/gbt9704//:$HYPERREF_DIR//:"

lualatex -interaction=nonstopmode -halt-on-error -file-line-error \
  -output-directory="$BUILD" "$HERE/header.tex" >"$BUILD/header.stdout" 2>&1 || {
    echo "FAIL: header compile"; tail -60 "$BUILD/header.stdout"; exit 1;
  }
[ -f "$BUILD/header.pdf" ] || { echo "FAIL: header.pdf missing"; exit 1; }
pdftotext "$BUILD/header.pdf" - | grep -q '教育部' || { echo 'FAIL: org missing'; exit 1; }
pdftotext "$BUILD/header.pdf" - | grep -q '财政部' || { echo 'FAIL: org2 missing'; exit 1; }
pdftotext "$BUILD/header.pdf" - | grep -q '文件' || { echo 'FAIL: file word missing'; exit 1; }
pdftotext "$BUILD/header.pdf" - | grep -q '教财' || { echo 'FAIL: number missing'; exit 1; }

lualatex -interaction=nonstopmode -halt-on-error -file-line-error \
  -output-directory="$BUILD" "$HERE/sign.tex" >"$BUILD/sign.stdout" 2>&1 || {
    echo "FAIL: sign compile"; tail -60 "$BUILD/sign.stdout"; exit 1;
  }
[ -f "$BUILD/sign.pdf" ] || { echo "FAIL: sign.pdf missing"; exit 1; }

lualatex -interaction=nonstopmode -halt-on-error -file-line-error \
  -output-directory="$BUILD" "$HERE/backmatter.tex" >"$BUILD/backmatter.stdout" 2>&1 || {
    echo "FAIL: backmatter compile"; tail -60 "$BUILD/backmatter.stdout"; exit 1;
  }
[ -f "$BUILD/backmatter.pdf" ] || { echo "FAIL: backmatter.pdf missing"; exit 1; }
pdftotext "$BUILD/sign.pdf" - | grep -q '教育部' || { echo 'FAIL: sign org missing'; exit 1; }
pdftotext "$BUILD/sign.pdf" - | grep -q '2026' || { echo 'FAIL: sign date missing'; exit 1; }
pdftotext "$BUILD/backmatter.pdf" - | grep -q '抄送' || { echo 'FAIL: backmatter copy missing'; exit 1; }
pdftotext "$BUILD/backmatter.pdf" - | grep -q '印发' || { echo 'FAIL: backmatter printer missing'; exit 1; }
pages=$(pdfinfo "$BUILD/backmatter.pdf" | awk '/^Pages:/ {print $2}')
[ "$pages" = "2" ] || { echo "FAIL: backmatter pages=$pages"; exit 1; }
if grep -q 'Overfull' "$BUILD/header.stdout" "$BUILD/sign.stdout" "$BUILD/backmatter.stdout"; then
  echo 'FAIL: overfull box'; grep -A2 'Overfull' "$BUILD/header.stdout" "$BUILD/sign.stdout" "$BUILD/backmatter.stdout"; exit 1
fi

echo "PASS: gbtheader + gbtsign (no-seal) + gbtbackmatter"
