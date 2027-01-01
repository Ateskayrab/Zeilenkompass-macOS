#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
dest="$PWD/Zeilenkompass.app"
stage=$(mktemp -d "$PWD/.zkbuild.XXXXXXXX")
trap 'find "$stage" -depth -delete' EXIT
contents="$stage/Zeilenkompass.app/Contents"
res="$contents/Resources"
mkdir -p "$contents/MacOS" "$res"
for file in Resources/*.js; do
    if [[ "$file" != Resources/test.js ]]; then cp "$file" "$res/"; fi
done
cp metrics.json expanded_metrics.json selective.json LICENSE DATA_LICENSE.md "$res/"
swift mac/icon.swift "$stage/AppIcon.iconset"
iconutil -c icns "$stage/AppIcon.iconset" -o "$res/AppIcon.icns"
cat > "$contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Zeilenkompass</string>
<key>CFBundleIdentifier</key><string>local.news-de.Zeilenkompass</string>
<key>CFBundleIconFile</key><string>AppIcon.icns</string>
<key>CFBundleName</key><string>Zeilenkompass</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>2.0.1</string>
<key>CFBundleVersion</key><string>3</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
sources=()
for file in mac/*.swift; do
    if [[ "$file" != mac/icon.swift ]]; then sources+=("$file"); fi
done
swiftc -target "$(uname -m)-apple-macosx14.0" -parse-as-library -swift-version 5 -O "${sources[@]}" -o "$contents/MacOS/Zeilenkompass"
codesign --force --sign - "$stage/Zeilenkompass.app"
codesign --verify --strict "$stage/Zeilenkompass.app"
if [[ -e "$dest" ]]; then
    [[ ! -L "$dest" && "$(plutil -extract CFBundleIdentifier raw "$dest/Contents/Info.plist")" == local.news-de.Zeilenkompass ]] || exit 1
    mv "$dest" "$stage/old.app"
fi
mv "$stage/Zeilenkompass.app" "$dest"
echo "$dest"
