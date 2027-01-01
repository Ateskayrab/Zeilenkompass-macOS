#!/bin/bash
# Verify an existing local build against the current source checkout.
set -euo pipefail
cd "$(dirname "$0")"
app=Zeilenkompass.app
res="$app/Contents/Resources"
plist="$app/Contents/Info.plist"
binary="$app/Contents/MacOS/Zeilenkompass"
fail() { echo "Verification failed: $*" >&2; exit 1; }

[[ -x "$binary" ]] || fail "Run bash build.sh first."
codesign --verify --strict --verbose "$app"
plutil -lint "$plist"
for key in CFBundleExecutable CFBundleName; do
    [[ $(plutil -extract "$key" raw "$plist") == Zeilenkompass ]] || fail "$key"
done
[[ $(plutil -extract CFBundleIconFile raw "$plist") == AppIcon.icns ]] || fail "Icon declaration"
[[ -s "$res/AppIcon.icns" ]] || fail "Missing application icon"
[[ $(head -c 4 "$res/AppIcon.icns") == icns ]] || fail "Invalid icon format"
[[ ! -e "$res/test.js" ]] || fail "Unexpected bundled tests"
for file in Resources/*.js metrics.json expanded_metrics.json selective.json LICENSE DATA_LICENSE.md; do
    [[ "$file" == Resources/test.js ]] && continue
    cmp "$file" "$res/${file##*/}" || fail "Rebuild to refresh $file"
done
[[ ! -e "$res/assistant" ]] || fail "Unexpected analysis worker"
node --test Resources/test.js
"$binary" --smoke-test
echo "Bundle verification passed."
