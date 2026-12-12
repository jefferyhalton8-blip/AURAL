#!/usr/bin/env bash
# macOS / Xcode only (run on a Mac with Xcode 16 or newer)
# Builds AURAL, archives it, and exports a signed IPA.
#
#   DEVELOPMENT_TEAM=ABCDE12345 SPOTIFY_CLIENT_ID=... ./make-ipa.sh development
#   DEVELOPMENT_TEAM=ABCDE12345 ./make-ipa.sh ad-hoc
#
set -euo pipefail

SCHEME="AURAL"
PROJECT="AURAL.xcodeproj"
METHOD="${1:-development}"
TEAM="${DEVELOPMENT_TEAM:-}"

if [[ -z "$TEAM" ]]; then
  echo "error: set DEVELOPMENT_TEAM to your 10-character Apple Team ID" >&2
  echo "       (Xcode > Settings > Accounts, or developer.apple.com > Membership)" >&2
  exit 1
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "error: Xcode is not installed on this machine" >&2
  exit 1
fi

BUILD_DIR="build"
ARCHIVE="$BUILD_DIR/AURAL.xcarchive"
EXPORT_DIR="$BUILD_DIR/export-$METHOD"
mkdir -p "$BUILD_DIR"
rm -rf "$ARCHIVE" "$EXPORT_DIR"

echo "==> Archiving ($SCHEME, team $TEAM)"
xcodebuild archive \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination "generic/platform=iOS" \
  -archivePath "$ARCHIVE" \
  DEVELOPMENT_TEAM="$TEAM" \
  CODE_SIGN_STYLE=Automatic \
  -allowProvisioningUpdates \
  ${SPOTIFY_CLIENT_ID:+SPOTIFY_CLIENT_ID="$SPOTIFY_CLIENT_ID"} \
  ${SPOTIFY_REDIRECT_URI:+SPOTIFY_REDIRECT_URI="$SPOTIFY_REDIRECT_URI"} \
  ${SOUNDCLOUD_CLIENT_ID:+SOUNDCLOUD_CLIENT_ID="$SOUNDCLOUD_CLIENT_ID"} \
  ${SOUNDCLOUD_REDIRECT_URI:+SOUNDCLOUD_REDIRECT_URI="$SOUNDCLOUD_REDIRECT_URI"}

EXPORT_PLIST="ExportOptions/Development.plist"
if [[ "$METHOD" == "ad-hoc" ]]; then
  EXPORT_PLIST="ExportOptions/AdHoc.plist"
fi

echo "==> Exporting IPA ($METHOD)"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportPath "$EXPORT_DIR" \
  -exportOptionsPlist "$EXPORT_PLIST" \
  -allowProvisioningUpdates

echo "==> Done"
find "$EXPORT_DIR" -maxdepth 1 -name "*.ipa" -print
