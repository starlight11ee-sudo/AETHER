#!/bin/sh
# AETHER for a-Shell. One-line install:
#   curl -fsSL https://starlight11ee-sudo.github.io/AETHER/install.sh | sh
# Downloads AETHER.zip from the same repo, unzips it, and puts the `aether`
# command in Documents/bin. Run again to update.

if [ "$TERM_PROGRAM" != "a-Shell" ]; then
  echo "AETHER runs in a-Shell or a-Shell mini (free on the App Store)."
  echo "Open it and run:"
  echo "  curl -fsSL https://starlight11ee-sudo.github.io/AETHER/install.sh | sh"
  exit 0
fi

DOCS="$HOME/Documents"
ZIPURL="${AETHER_ZIP:-https://github.com/starlight11ee-sudo/AETHER/raw/main/AETHER.zip}"
DST="$DOCS/aether"
WORK="$DOCS/.aether_install"

ok=1
rm -rf "$WORK"
mkdir -p "$WORK" "$DOCS/bin" "$DST" 2>/dev/null || { echo "Cannot write in $DOCS."; ok=0; }

if [ "$ok" = 1 ]; then
  echo "Downloading AETHER..."
  curl -fsSL -o "$WORK/AETHER.zip" "$ZIPURL" || { echo "Download failed: check Wi-Fi and run the line again."; ok=0; }
fi
if [ "$ok" = 1 ]; then
  # a-Shell's sh cannot find `unzip`, so unpack with python3 (a helper file, not -c)
  printf 'import sys, zipfile\nzipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])\n' > "$WORK/unz.py"
  python3 "$WORK/unz.py" "$WORK/AETHER.zip" "$WORK" || { echo "Unzip failed: run the line again."; ok=0; }
fi

SRC=""
if [ "$ok" = 1 ]; then
  for d in "$WORK"/*; do
    [ -f "$d/aether/aether.py" ] && [ -f "$d/aether/aether_core/__init__.py" ] && SRC="$d"
  done
  [ -n "$SRC" ] || { echo "The zip holds no AETHER."; ok=0; }
fi

if [ "$ok" = 1 ]; then
  rm -rf "$DST/aether_core"
  cp -R "$SRC/aether/aether_core" "$DST/aether_core" \
    && cp "$SRC/aether/aether.py" "$DST/aether.py" \
    && cp "$SRC/bin/aether" "$DOCS/bin/aether" \
    && chmod 755 "$DOCS/bin/aether" || { echo "Could not put AETHER in place."; ok=0; }
fi

rm -rf "$WORK"
if [ "$ok" = 1 ]; then
  echo "Installed. Opening AETHER... (next time just type: aether)"
  # stdin from /dev/null: this script itself is the pipe, AETHER must not read it
  python3 "$DOCS/bin/aether" < /dev/null
fi
