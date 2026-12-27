#!/bin/bash
# Builds dist/Kudzu-<version>.dmg.
#
# Without options the app is signed ad hoc, and macOS blocks its first launch on other Macs.
# To distribute it without that warning, sign with a Developer ID and notarize:
#
#   SIGN_IDENTITY="Developer ID Application: Name (TEAMID)" NOTARY_PROFILE=kudzu ./build-dmg.sh
#
# NOTARY_PROFILE is a keychain profile created once with `xcrun notarytool store-credentials`.
set -euo pipefail
cd "$(dirname "$0")"

SIGN_IDENTITY="${SIGN_IDENTITY:--}"
NOTARY_PROFILE="${NOTARY_PROFILE:-}"

if [[ -n "$NOTARY_PROFILE" && "$SIGN_IDENTITY" == "-" ]]; then
    echo "NOTARY_PROFILE requires SIGN_IDENTITY: Apple only notarizes apps signed with a Developer ID." >&2
    exit 1
fi

staging="$(mktemp -d)"
chmod 755 "$staging" # Becomes the root of the image, and mktemp makes it private.
trap 'rm -rf "$staging"' EXIT
app="$staging/Kudzu.app"

echo "Building…"
# Strip debug symbols: they contain the full paths of the source files, including the user name.
xcodebuild -project Kudzu.xcodeproj -scheme Kudzu -configuration Release \
    -destination "generic/platform=macOS" -derivedDataPath .build-xcode -quiet \
    DEPLOYMENT_POSTPROCESSING=YES STRIP_INSTALLED_PRODUCT=YES STRIP_STYLE=debugging build
ditto .build-xcode/Build/Products/Release/Kudzu.app "$app"

if [[ "$SIGN_IDENTITY" != "-" ]]; then
    echo "Signing…"
    codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$app"
fi
codesign --verify --strict "$app"

version="$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")"
dmg="dist/Kudzu-$version.dmg"

echo "Packaging…"
mkdir -p dist
ln -s /Applications "$staging/Applications"
hdiutil create -volname Kudzu -srcfolder "$staging" -fs HFS+ -format UDZO -ov -quiet "$dmg"

if [[ "$SIGN_IDENTITY" != "-" ]]; then
    codesign --timestamp --sign "$SIGN_IDENTITY" "$dmg"
fi
if [[ -n "$NOTARY_PROFILE" ]]; then
    echo "Notarizing…"
    xcrun notarytool submit "$dmg" --keychain-profile "$NOTARY_PROFILE" --wait
    xcrun stapler staple "$dmg"
fi

echo "Done: $PWD/$dmg"
