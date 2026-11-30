#!/bin/bash
# First-run install for "FX30 Open Gate.app". Copies the kit the app carries (read-only inside the app) to
#   ~/Library/Application Support/FX30 Open Gate/kit-<commit>/
# where it can keep its Python environment and its session folders, and sets up that environment once
# (the kit's own setup.command: a venv with pyusb, pycryptodomex and libusb-package; needs Python 3.9+ and
# the internet the first time). Prints the installed kit's macos folder on its last line.
#   install_kit.sh <kit folder inside the app> <kit commit>
set -u
# Apps start with a short PATH: add where python.org and Homebrew put python3. Without any Python, /usr/bin/python3
# makes macOS offer to install the Command Line Tools (which include Python 3).
export PATH="/Library/Frameworks/Python.framework/Versions/Current/bin:/usr/local/bin:/opt/homebrew/bin:$PATH"
SRC="$1"; COMMIT="$2"
BASE="$HOME/Library/Application Support/FX30 Open Gate"
DEST="$BASE/kit-${COMMIT:0:12}"
LOG="$BASE/setup.log"
mkdir -p "$BASE" || exit 1

if [ ! -f "$DEST/.copied" ]; then
  rm -rf "$DEST" "$DEST.partial"
  cp -R "$SRC" "$DEST.partial" || { echo "Could not copy the kit to $BASE"; exit 1; }
  # The copy inherits the download's quarantine flag from the app; without removing it, macOS would refuse to
  # open the kit's own launchers in Terminal. Only this copy of the kit is changed.
  xattr -dr com.apple.quarantine "$DEST.partial" 2>/dev/null
  chmod +x "$DEST.partial"/macos/*.command "$DEST.partial"/macos/run.sh
  touch "$DEST.partial/.copied"
  mv "$DEST.partial" "$DEST" || exit 1
fi

if [ ! -x "$DEST/macos/.venv/bin/python" ] || ! "$DEST/macos/.venv/bin/python" -c 'import usb, libusb_package, Cryptodome' 2>/dev/null; then
  if ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' >/dev/null 2>&1; then
    echo "NEED_PYTHON"
    exit 3
  fi
  rm -rf "$DEST/macos/.venv"
  (cd "$DEST/macos" && /bin/bash setup.command </dev/null) >"$LOG" 2>&1
  if ! "$DEST/macos/.venv/bin/python" -c 'import usb, libusb_package, Cryptodome' 2>/dev/null; then
    tail -5 "$LOG"
    echo "SETUP_FAILED"
    exit 4
  fi
fi
echo "$DEST/macos"
