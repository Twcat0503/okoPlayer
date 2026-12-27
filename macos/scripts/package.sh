#!/bin/sh
# Build the Mac app for release and pack it as a disk image:
#   macos/scripts/package.sh
#
# Always signs ad hoc, whatever Signing.local.xcconfig says: a personal
# development certificate would put its owner's name in the app. The app is not
# notarized, so a downloaded copy has to be allowed in System Settings once.
set -eu

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/target/package"
APP="$OUT/xcode/Build/Products/Release/okoPlayer.app"

fail() {
    echo "error: $1" >&2
    exit 1
}

mkdir -p "$OUT"
echo "Building okoPlayer (log: target/package/build.log)"
xcodebuild -project "$ROOT/macos/okoPlayer.xcodeproj" -scheme okoPlayer \
    -configuration Release -derivedDataPath "$OUT/xcode" \
    CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= \
    build >"$OUT/build.log" 2>&1 || fail "the build failed, see target/package/build.log"

codesign --verify --strict "$APP" || fail "the signature is not valid"
codesign -dv "$APP" 2>&1 | grep -q '^Signature=adhoc$' || fail "the app is not signed ad hoc"
if codesign -d --entitlements - "$APP" 2>/dev/null | grep -q 'get-task-allow'; then
    fail "the app allows debugging"
fi
cmp -s "$APP/Contents/Resources/Licenses.txt" "$ROOT/macos/Resources/Licenses.txt" || fail "Licenses.txt is missing or old"
for folder in "$HOME" "$ROOT"; do
    if grep -r -a -q -F "$folder/" "$APP"; then
        fail "the app contains paths of this computer"
    fi
done

VERSION="$(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist")"
NAME="okoPlayer-$VERSION-macos-arm64.dmg"
STAGE="$(mktemp -d "$OUT/stage.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
# mktemp closes the folder to others, and the disk image keeps its mode.
chmod 755 "$STAGE"
ditto "$APP" "$STAGE/okoPlayer.app"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname okoPlayer -srcfolder "$STAGE" -format UDZO -ov -quiet "$OUT/$NAME"
hdiutil verify -quiet "$OUT/$NAME" || fail "the disk image is damaged"

cd "$OUT"
shasum -a 256 "$NAME" | tee "$NAME.sha256"
echo "target/package/$NAME"
