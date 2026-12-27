#!/usr/bin/env bash
# Simple Timer (Firefox) - XPI ビルドスクリプト
# 使い方: ./build.sh [出力ディレクトリ(既定: dist)]
# リポジトリ直下では Chrome 版と Firefox 版が同居しているため、
# Firefox 用ファイル (*-firefox.*) を一時フォルダへ正式名でコピーしてから圧縮します。
# （README.md / build.sh / tests/ はXPIに含めません）
set -euo pipefail
cd "$(dirname "$0")"

VERSION="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' manifest-firefox.json | head -n1)"
OUT="${1:-dist}"
XPI="$OUT/simple-timer-extension-${VERSION}-firefox.xpi"

# 元ファイル -> XPI 内の名前
declare -A FILES=(
  [manifest-firefox.json]=manifest.json
  [background-firefox.js]=background.js
  [audio.js]=audio.js
  [popup-firefox.html]=popup.html
  [popup-firefox.css]=popup.css
  [popup-firefox.js]=popup.js
  [icons/icon16.png]=icons/icon16.png
  [icons/icon32.png]=icons/icon32.png
  [icons/icon48.png]=icons/icon48.png
  [icons/icon128.png]=icons/icon128.png
)

for f in "${!FILES[@]}"; do
  [ -f "$f" ] || { echo "ファイルが見つかりません: $f" >&2; exit 1; }
done

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
for src in "${!FILES[@]}"; do
  mkdir -p "$STAGE/$(dirname "${FILES[$src]}")"
  cp "$src" "$STAGE/${FILES[$src]}"
done

mkdir -p "$OUT"
rm -f "$XPI"
# zip はカレント相対で書くので、絶対パス化してからステージ側で圧縮する
XPI_ABS="$(cd "$OUT" && pwd)/$(basename "$XPI")"
(cd "$STAGE" && zip -X -9 -q "$XPI_ABS" "${FILES[@]}")
echo "作成しました: $XPI"
unzip -l "$XPI"
