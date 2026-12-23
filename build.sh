#!/bin/zsh
# Builds Loop Timer and installs it in /Applications.
set -e
cd ${0:A:h}
app="build/Loop Timer.app"
rm -rf build; mkdir -p $app/Contents/{MacOS,Resources} build/icon.iconset
swiftc -O -parse-as-library -target $(uname -m)-apple-macos14.0 Model.swift App.swift -o $app/Contents/MacOS/LoopTimer
swift icon.swift build/icon.png
for s in 16 32 128 256 512; do
  sips -z $s $s build/icon.png --out build/icon.iconset/icon_${s}x$s.png >/dev/null
  sips -z $((s*2)) $((s*2)) build/icon.png --out build/icon.iconset/icon_${s}x$s@2x.png >/dev/null
done
iconutil -c icns build/icon.iconset -o $app/Contents/Resources/icon.icns
cat > $app/Contents/Info.plist <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Loop Timer</string>
<key>CFBundleExecutable</key><string>LoopTimer</string>
<key>CFBundleIdentifier</key><string>local.loop-timer</string>
<key>CFBundleIconFile</key><string>icon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
codesign --force --sign - $app
ditto $app "/Applications/Loop Timer.app"
