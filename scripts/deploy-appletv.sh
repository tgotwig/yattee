#!/usr/bin/env bash
# Builds Yattee and puts it on the Apple TV: install, then launch.
# Signs with a free Apple developer account (personal team), which can't use
# paid capabilities, so a temporary project copy drops the Top Shelf extension.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SOURCE_PROJECT="$ROOT/Yattee.xcodeproj"
FREE_PROJECT="$ROOT/Yattee-Free.xcodeproj"
OUTPUT_DIR="$ROOT/build/Free-Device"
TEAM_ID=${TEAM_ID:-35UMJLB77N}
DEVICE=${DEVICE:-00008110-00111D6E2E86801E}
BUNDLE_ID=${BUNDLE_ID:-com.tgotwig.yattee.local}
ENTITLEMENTS="Yattee/Yattee-Free.entitlements"
# Shown on the Home screen of the app.
GIT_COMMIT=$(git -C "$ROOT" rev-parse HEAD | cut -c1-6)

cleanup() {
    rm -rf "$FREE_PROJECT"
}
trap cleanup EXIT

rm -rf "$FREE_PROJECT"
cp -R "$SOURCE_PROJECT" "$FREE_PROJECT"

# Remove the paid-capability Top Shelf extension from this temporary project.
# The real project remains unchanged. Anchor on list entries so object definitions
# elsewhere in the project stay valid.
sed -i '' \
    -e '/37C0AAAA00000000AAAA000C \/\* YatteeTopShelf.appex in Embed Foundation Extensions \*\/,$/d' \
    -e '/37C0AAAA00000000AAAA0007 \/\* PBXTargetDependency \*\/,$/d' \
    "$FREE_PROJECT/project.pbxproj"
sed -i '' \
    's/container:Yattee.xcodeproj/container:Yattee-Free.xcodeproj/g' \
    "$FREE_PROJECT/xcshareddata/xcschemes/Yattee.xcscheme"

xcodebuild \
    -quiet \
    -project "$FREE_PROJECT" \
    -scheme Yattee \
    -configuration Debug \
    -sdk appletvos \
    -destination "id=$DEVICE" \
    -allowProvisioningUpdates \
    -allowProvisioningDeviceRegistration \
    CONFIGURATION_BUILD_DIR="$OUTPUT_DIR" \
    CODE_SIGN_STYLE=Automatic \
    DEVELOPMENT_TEAM="$TEAM_ID" \
    PRODUCT_BUNDLE_IDENTIFIER="$BUNDLE_ID" \
    CODE_SIGN_ENTITLEMENTS="$ENTITLEMENTS" \
    REGISTER_APP_GROUPS=NO \
    GIT_COMMIT="$GIT_COMMIT" \
    build

APP="$OUTPUT_DIR/Yattee.app"
if [[ ! -d "$APP" ]]; then
    echo "Expected app bundle not found: $APP" >&2
    exit 1
fi

xcrun devicectl device install app --device "$DEVICE" "$APP"
xcrun devicectl device process launch --device "$DEVICE" "$BUNDLE_ID"
