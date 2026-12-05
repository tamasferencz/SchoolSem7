#!/bin/bash
# A Macen fut. Hasznalat: pack.sh <feladat mappa>
KIT="$(cd "$(dirname "$0")/.." && pwd)"
d="$1"; [ -f "$d" ] && d="$(dirname "$d")"
case "$d" in */tests|*/tests/) d="$(dirname "$d")" ;; esac
d="$(cd "$KIT/$d" 2>/dev/null || cd "$d" && pwd)"
name="$(basename "$d")"
rm -f "$d"/while "$d"/lex.yy.cc "$d"/parse.cc "$d"/Parserbase.h
mkdir -p "$KIT/beadas"
zipf="$KIT/beadas/${name}-$(date +%H%M%S).zip"
( cd "$(dirname "$d")" && zip -r "$zipf" "$name" -x '*.DS_Store' >/dev/null )
echo "== $zipf"
unzip -l "$zipf"
echo "Ellenorizd: benne van-e a while.l, while.y, semantics.h, es nem 0 bajtosak."
