#!/bin/zsh
# Usage: ./build.sh            builds build/SIDETRACK.app
#        ./build.sh --test     builds and runs the tests
#        ./build.sh --install  builds, then replaces the app in $INSTALL_DIR
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build

# The macOS 27 SDK needs a SwiftUI macro plug-in that only ships with Xcode, so an older SDK comes first.
SDK_DIR=/Library/Developer/CommandLineTools/SDKs
SDK=${SDKROOT:-}
for candidate in MacOSX26.5.sdk MacOSX26.sdk MacOSX15.2.sdk MacOSX.sdk; do
  [[ -z $SDK && -d $SDK_DIR/$candidate ]] && SDK=$SDK_DIR/$candidate
done
compile() {
  swiftc -swift-version 6 -warnings-as-errors -sdk "$SDK" -target arm64-apple-macos14.0 "$@"
}

if [[ ${1:-} == --test ]]; then
  compile -Onone -module-name SidetrackTests Sources/Core/*.swift Tests/*.swift -o build/tests
  exec build/tests
fi

APP=build/SIDETRACK.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
compile -O -parse-as-library -module-name SIDETRACK \
  Sources/Core/*.swift Sources/App/*.swift -o "$APP/Contents/MacOS/SIDETRACK"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
echo "built $APP"

if [[ ${1:-} == --install ]]; then
  INSTALL_DIR=${INSTALL_DIR:-/Applications/Avocado/Hardware Companions}
  # Copied next to the old app first, so a failed copy never leaves the Mac without one.
  STAGED="$INSTALL_DIR/.SIDETRACK.new.app"
  rm -rf "$STAGED"
  ditto "$APP" "$STAGED"
  pkill -x SIDETRACK || true
  rm -rf "$INSTALL_DIR/SIDETRACK.app"
  mv "$STAGED" "$INSTALL_DIR/SIDETRACK.app"
  echo "installed $INSTALL_DIR/SIDETRACK.app"
fi
