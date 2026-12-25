#!/bin/sh
# Xcode Cloud, after the clone: bring in the Xcode project Unity exported.
# Unity cannot run on Apple's build machines, so the export is made on the studio PC (Tools/ios-export.sh or its
# equivalent) and published as this repository's `ios-latest` release. The project committed beside this script is a
# stand-in so Xcode Cloud has something to open; everything in it is replaced here.
set -eu
REPO="mrnickrushing/thetrail"
HERE="$CI_PRIMARY_REPOSITORY_PATH/xcodecloud"
TMP="$(mktemp -d)"
echo "Fetching the exported Xcode project from $REPO (ios-latest)"
curl -fsSL --retry 3 -o "$TMP/ios-xcode.zip" "https://github.com/$REPO/releases/download/ios-latest/ios-xcode.zip"
shasum -a 256 "$TMP/ios-xcode.zip"
unzip -q "$TMP/ios-xcode.zip" -d "$TMP/x"
test -d "$TMP/x/ios/Unity-iPhone.xcodeproj"
[ -f "$TMP/x/ios/EXPORT.json" ] && cat "$TMP/x/ios/EXPORT.json" || true
# The export must never bring its own build scripts or package pins: those are the reviewed ones in this folder.
rm -rf "$TMP/x/ios/ci_scripts"
# shortcut: builds whatever export is published as ios-latest (only repo writers can publish one); pin the zip's
# SHA-256 and source commit in this folder if exports ever come from more than one machine.
rm -rf "$HERE/Unity-iPhone.xcodeproj"
cp -R "$TMP/x/ios/." "$HERE/"
rm -rf "$TMP"
PLIST="$HERE/Info.plist"
# Xcode Cloud stamps its own build number on the archive (the counter is set in App Store Connect > Xcode Cloud >
# Settings > Build Number, and is set above the builds made before).
/usr/libexec/PlistBuddy -c "Add :ITSAppUsesNonExemptEncryption bool false" "$PLIST" 2>/dev/null || /usr/libexec/PlistBuddy -c "Set :ITSAppUsesNonExemptEncryption false" "$PLIST"
echo "version $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST") cloud build $CI_BUILD_NUMBER"
