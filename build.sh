#!/bin/zsh
# Builds noTunesRevived.app.
#   ./build.sh            build for this Mac's architecture
#   UNIVERSAL=1 ./build.sh   build an arm64 + x86_64 universal binary
#   VERSION=1.2.3 ./build.sh set the bundle version (default: latest git tag)
#   ./build.sh install    also copy to ~/Applications, add a login item and launch it
set -e
cd "$(dirname "$0")"
APP=noTunesRevived.app
NAME=noTunesRevived
MIN_OS=12.0
VERSION=${VERSION:-$(git describe --tags --abbrev=0 2>/dev/null | sed "s/^v//")}
VERSION=${VERSION:-0.0.0}

rm -rf $APP && mkdir -p $APP/Contents/MacOS $APP/Contents/Resources
if [[ -n "$UNIVERSAL" ]]; then
  T=$(mktemp -d)
  swiftc -O -target arm64-apple-macos$MIN_OS main.swift -o $T/arm64
  swiftc -O -target x86_64-apple-macos$MIN_OS main.swift -o $T/x86_64
  lipo -create $T/arm64 $T/x86_64 -output $APP/Contents/MacOS/$NAME
else
  swiftc -O -target $(uname -m)-apple-macos$MIN_OS main.swift -o $APP/Contents/MacOS/$NAME
fi

cp assets/tray-on.png assets/tray-off.png LICENSE assets/LICENSE-noTunes $APP/Contents/Resources/
ICONSET=$(mktemp -d)/AppIcon.iconset && mkdir -p $ICONSET
for s in 16 32 128 256 512; do
  sips -z $s $s assets/AppIcon.png --out $ICONSET/icon_${s}x${s}.png >/dev/null
  sips -z $((s*2)) $((s*2)) assets/AppIcon.png --out $ICONSET/icon_${s}x${s}@2x.png >/dev/null
done
iconutil -c icns $ICONSET -o $APP/Contents/Resources/AppIcon.icns

cat > $APP/Contents/Info.plist <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>$NAME</string>
<key>CFBundleIdentifier</key><string>local.notunesrevived</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleName</key><string>$NAME</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>LSMinimumSystemVersion</key><string>$MIN_OS</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - $APP 2>/dev/null || true
echo "built $APP ($VERSION)"

if [[ "$1" == install ]]; then
  DEST=~/Applications/$APP
  # Quit a running copy so the new build actually takes over.
  osascript -e 'if application id "local.notunesrevived" is running then tell application id "local.notunesrevived" to quit' 2>/dev/null || true
  pkill -x $NAME 2>/dev/null || true
  mkdir -p ~/Applications && rm -rf $DEST && cp -R $APP ~/Applications/
  # Replace any existing login item instead of adding a duplicate on every install.
  osascript -e "tell application \"System Events\"
    delete (every login item whose name is \"$NAME\")
    make login item at end with properties {path:\"$DEST\", hidden:true}
  end tell" >/dev/null
  open $DEST
  echo "installed to $DEST and added login item"
fi
