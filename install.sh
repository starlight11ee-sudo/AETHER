#!/bin/sh
# AETHER for a-Shell. One-line install:
#   curl -fsSL https://starlight11ee-sudo.github.io/AETHER/install.sh | sh
# Installs into the hidden folder Documents/.aether and adds the command `x`
# (type x and press Return to open AETHER). Run the line again to update.

if [ "$TERM_PROGRAM" != "a-Shell" ]; then
  echo "AETHER runs in a-Shell or a-Shell mini (free on the App Store)."
  echo "Open it and run:"
  echo "  curl -fsSL https://starlight11ee-sudo.github.io/AETHER/install.sh | sh"
  exit 0
fi

DOCS="$HOME/Documents"
ZIPURL="${AETHER_ZIP:-https://github.com/starlight11ee-sudo/AETHER/raw/main/AETHER.zip}"
DST="$DOCS/.aether"
OLD="$DOCS/aether"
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
  # an earlier install in the visible Documents/aether: take its data (pairing, Apple ID) along
  if [ -d "$OLD" ]; then
    for f in "$OLD"/* "$OLD"/.[!.]*; do
      [ -e "$f" ] || continue
      n=$(basename "$f")
      case "$n" in aether_core|aether.py|__pycache__) continue ;; esac
      [ -e "$DST/$n" ] || mv "$f" "$DST/$n"
    done
    rm -rf "$OLD" "$DOCS/bin/aether"
    echo "Moved your old data into the hidden folder."
  fi
  rm -rf "$DST/aether_core"
  cp -R "$SRC/aether/aether_core" "$DST/aether_core" \
    && cp "$SRC/aether/aether.py" "$DST/aether.py" \
    || { echo "Could not put AETHER in place."; ok=0; }
fi

if [ "$ok" = 1 ]; then
  # the command `x`: points AETHER at the hidden folder, then runs it
  printf '%s\n' \
    '#!/usr/bin/env python3' \
    'import os, runpy, sys' \
    'd = os.path.expanduser("~/Documents/.aether")' \
    'os.environ["AETHER_HOME"] = d' \
    'sys.path.insert(0, d)' \
    'runpy.run_path(os.path.join(d, "aether.py"), run_name="__main__")' \
    > "$DOCS/bin/x" && chmod 755 "$DOCS/bin/x" || { echo "Could not create the x command."; ok=0; }
fi

rm -rf "$WORK"
if [ "$ok" = 1 ]; then
  echo "Installed. Opening AETHER... (next time just type: x)"
  # stdin from /dev/null: this script itself is the pipe, AETHER must not read it
  python3 "$DOCS/bin/x" < /dev/null
fi
