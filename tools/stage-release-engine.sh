#!/bin/bash
# Lays out the engine of a published release as tools/build-appx.sh expects a
# Chromium build ($VW_SRC/$VW_OUT), so the shell can be rebuilt and packed
# without building Chromium. For changes to app/ alone: the engine is the
# release's, built from the sources that release was tagged at.
#
# Usage: stage-release-engine.sh <Venetium_..._ARM.appx> <VW_SRC directory>
set -e
APPX="$1"
SRC="$2"
[ -f "$APPX" ] && [ -n "$SRC" ] || { echo "usage: $0 <appx> <VW_SRC>" >&2; exit 2; }
OUT="$SRC/${VW_OUT:-out/w10m}"
TMP="$SRC/unpacked"

mkdir -p "$TMP" "$OUT/vw_chrome/locales" "$OUT/venetium_filters" "$SRC/chrome"
python -m zipfile -e "$APPX" "$TMP"

for f in venetium_engine.dll venetium_engine.pak icudtl.dat snapshot_blob.bin \
         libEGL.dll libGLESv2.dll; do
  cp "$TMP/$f" "$OUT/$f"
done
[ -f "$TMP/v8_context_snapshot.bin" ] && cp "$TMP/v8_context_snapshot.bin" "$OUT/"
cp "$TMP/chrome_100_percent.pak" "$TMP/chrome_200_percent.pak" "$TMP/resources.pak" \
   "$OUT/vw_chrome/"
cp "$TMP/locales/"*.pak "$OUT/vw_chrome/locales/"
cp "$TMP/venetium_filters/"* "$OUT/venetium_filters/"

# The version build-appx.sh reads: the first three fields of the package's.
VERSION="$(tr -d '\r' < "$TMP/AppxManifest.xml" | sed -n 's/^ *Version="\([0-9.]*\)".*/\1/p' | head -1)"
IFS=. read -r MAJOR BUILD PATCH _ <<< "$VERSION"
[ -n "$PATCH" ] || { echo "no version in $APPX" >&2; exit 1; }
printf 'MAJOR=%s\nMINOR=0\nBUILD=%s\nPATCH=%s\n' "$MAJOR" "$BUILD" "$PATCH" > "$SRC/chrome/VERSION"
echo "engine of $VERSION in $OUT"
