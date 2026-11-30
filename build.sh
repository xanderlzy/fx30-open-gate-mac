#!/bin/bash
# Builds dist/FX30-Open-Gate-mac.zip: "FX30 Open Gate.app" with the kit at the commit in KIT_COMMIT inside it.
#   ./build.sh                 fetch the kit from GitHub at that commit
#   ./build.sh <kit clone>     take it from a local clone of ArcaneLantern/fx30-open-gate-test instead
set -euo pipefail
cd "$(dirname "$0")"
COMMIT="$(tr -d '[:space:]' < KIT_COMMIT)"
APP="build/FX30 Open Gate.app"
KIT="build/kit"
rm -rf build dist && mkdir -p build dist "$KIT"

# Only the parts of the kit the Mac apply needs: the macOS launchers and the tools they run, with the kit's
# licence and notes. (Not the Android app, the Windows launchers, contrib or camera_private.)
PARTS=(LICENSE README.md PORT_NOTES.md macos windows/requirements.txt windows/tools)
if [ $# -ge 1 ]; then
  git -C "$1" cat-file -e "$COMMIT^{commit}"
  git -C "$1" archive "$COMMIT" "${PARTS[@]}" | tar -x -C "$KIT"
else
  curl -fsSL "https://codeload.github.com/ArcaneLantern/fx30-open-gate-test/tar.gz/$COMMIT" \
    | tar -xz -C "$KIT" --strip-components 1 $(printf "fx30-open-gate-test-$COMMIT/%s " "${PARTS[@]}")
fi
cp src/quick_apply.command src/app_apply.command "$KIT/macos/"
chmod +x "$KIT"/macos/*.command "$KIT/macos/run.sh"

osacompile -o "$APP" src/FX30OpenGate.applescript
cp -R "$KIT" "$APP/Contents/Resources/kit"
cp src/install_kit.sh KIT_COMMIT "$APP/Contents/Resources/"
cp LICENSE "$APP/Contents/Resources/LICENSE.txt"
chmod +x "$APP/Contents/Resources/install_kit.sh"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier io.github.fx30-open-gate-mac" "$APP/Contents/Info.plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string io.github.fx30-open-gate-mac" "$APP/Contents/Info.plist"
codesign --force --deep -s - "$APP"

(cd build && ditto -c -k --keepParent "FX30 Open Gate.app" ../dist/FX30-Open-Gate-mac.zip)
(cd dist && shasum -a 256 FX30-Open-Gate-mac.zip > FX30-Open-Gate-mac.zip.sha256)
echo "Built dist/FX30-Open-Gate-mac.zip (kit $COMMIT)"
cat dist/FX30-Open-Gate-mac.zip.sha256
