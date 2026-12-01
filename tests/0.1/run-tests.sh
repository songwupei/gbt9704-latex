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

for tex in twoside notes toc; do
  echo "== $tex =="
  lualatex -interaction=nonstopmode -halt-on-error -file-line-error \
    -output-directory="$BUILD" "$HERE/$tex.tex" >"$BUILD/$tex.1.stdout" 2>&1 || {
      echo "FAIL: $tex compile"; tail -40 "$BUILD/$tex.1.stdout"; exit 1;
    }
  [ -f "$BUILD/$tex.pdf" ] || { echo "FAIL: $tex.pdf missing"; exit 1; }
done

# TOC 需要第二遍才有条目
lualatex -interaction=nonstopmode -halt-on-error -file-line-error \
  -output-directory="$BUILD" "$HERE/toc.tex" >"$BUILD/toc.2.stdout" 2>&1 || {
    echo "FAIL: toc second pass"; tail -40 "$BUILD/toc.2.stdout"; exit 1;
  }

pages=$(pdfinfo "$BUILD/twoside.pdf" | awk '/^Pages:/ {print $2}')
[ "$pages" = "2" ] || { echo "FAIL: twoside pages=$pages"; exit 1; }
pages=$(pdfinfo "$BUILD/toc.pdf" | awk '/^Pages:/ {print $2}')
[ "$pages" = "2" ] || { echo "FAIL: toc pages=$pages"; exit 1; }

pdftotext -f 1 -l 1 "$BUILD/toc.pdf" - | grep -q '目' || { echo 'FAIL: toc title missing'; exit 1; }
pdftotext "$BUILD/toc.pdf" - | grep -q '总体要求' || { echo 'FAIL: toc entry missing'; exit 1; }
pdftotext "$BUILD/notes.pdf" - | grep -q '此件公开发布' || { echo 'FAIL: notes text missing'; exit 1; }
pdftotext -f 2 -l 2 "$BUILD/twoside.pdf" - | grep -q '2' || { echo 'FAIL: page 2 number missing'; exit 1; }

echo "PASS: twoside + notes + gongwentoc"
