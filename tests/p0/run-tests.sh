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

# 本机 TinyTeX 的 fontconfig 索引不完整；若存在 zhfonts，就让 luaotfload
# 通过 XDG_CONFIG_HOME 读到它（完整 TeX Live 可跳过这段）。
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
# TinyTeX 的 ls-R 可能没收录 nameref；把 hyperref 目录显式加进来
HYPERREF_DIR=$(dirname "$(kpsewhich hyperref.sty)")
export TEXINPUTS="$ROOT/gbt9704//:$HYPERREF_DIR//:"

for tex in names minimal; do
  echo "== $tex =="
  lualatex -interaction=nonstopmode -halt-on-error -file-line-error \
    -output-directory="$BUILD" "$HERE/$tex.tex" >"$BUILD/$tex.stdout" 2>&1 || {
      echo "FAIL: $tex compile"; tail -40 "$BUILD/$tex.stdout"; exit 1;
    }
  [ -f "$BUILD/$tex.pdf" ] || { echo "FAIL: $tex.pdf missing"; exit 1; }
done

grep -q 'GBT-TEST:CONTENTSNAME=目录' "$BUILD/names.log" || { echo 'FAIL: contentsname'; exit 1; }
grep -q 'GBT-TEST:FIGURENAME=图' "$BUILD/names.log" || { echo 'FAIL: figurename'; exit 1; }
grep -q 'GBT-TEST:TABLENAME=表' "$BUILD/names.log" || { echo 'FAIL: tablename'; exit 1; }

if grep -qE 'xcolor Error|Command \\st undefined|Command \\ul undefined' "$BUILD/minimal.log"; then
  echo 'FAIL: P0 regression error still present'
  grep -nE 'xcolor Error|Command \\st undefined|Command \\ul undefined' "$BUILD/minimal.log"
  exit 1
fi

# P0-2: Sarasa 缺失时必须回退，而不是报错
echo "== fallback (no Sarasa) =="
mkdir -p "$BUILD/fallback"
sed 's/Sarasa Mono SC/Missing Sarasa Test Font/g' "$ROOT/gbt9704/gbt9704.cls" > "$BUILD/fallback/gbt9704.cls"
cp "$ROOT/gbt9704/gbt9704-layout.def" "$BUILD/fallback/"
TEXINPUTS="$BUILD/fallback//:$HYPERREF_DIR//:" lualatex -interaction=nonstopmode -halt-on-error \
  -output-directory="$BUILD/fallback" "$HERE/names.tex" >"$BUILD/fallback/names.stdout" 2>&1 || {
    echo "FAIL: missing-Sarasa fallback"; tail -40 "$BUILD/fallback/names.stdout"; exit 1;
  }
[ -f "$BUILD/fallback/names.pdf" ] || { echo "FAIL: fallback PDF missing"; exit 1; }

echo "PASS: names + layout.def/xcolor + missing-Sarasa fallback"
