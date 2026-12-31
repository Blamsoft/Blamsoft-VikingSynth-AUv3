#!/bin/bash
# Build the Viking framework for the iOS simulator and check state save/restore.
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
DERIVED="${DERIVED_DATA:-/tmp/viking-state-test}"
xcodebuild \
    -project "$ROOT/VK1/iOSAUInstrument/Viking.xcodeproj" \
    -scheme VikingFramework \
    -configuration Debug \
    -sdk iphonesimulator \
    -destination 'generic/platform=iOS Simulator' \
    -derivedDataPath "$DERIVED" \
    CODE_SIGNING_ALLOWED=NO \
    build >/tmp/viking-state-build.log

FRAMEWORK="$DERIVED/Build/Products/Debug-iphonesimulator/VikingFramework.framework"
xcrun --sdk iphonesimulator clang++ -fobjc-arc -fmodules \
    -isysroot "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
    -mios-simulator-version-min=15.0 \
    -I"$ROOT/VK1/iOSAUInstrument/VikingFramework" \
    -F"$DERIVED/Build/Products/Debug-iphonesimulator" \
    -framework Foundation -framework AudioToolbox -framework VikingFramework \
    -Wl,-rpath,"$DERIVED/Build/Products/Debug-iphonesimulator" \
    "$ROOT/tests/state_restore_test.mm" \
    -o /tmp/viking_state_restore_test

DEVICE="${SIMULATOR_UDID:-}"
if [ -z "$DEVICE" ]; then
    DEVICE="$(xcrun simctl list devices booted | awk -F '[()]' '/Booted/ { print $2; exit }')"
fi
if [ -z "$DEVICE" ]; then
    echo "Boot an iOS simulator before running the state restore test."
    exit 1
fi
SIMCTL_CHILD_DYLD_FRAMEWORK_PATH="$DERIVED/Build/Products/Debug-iphonesimulator" \
    xcrun simctl spawn "$DEVICE" /tmp/viking_state_restore_test
