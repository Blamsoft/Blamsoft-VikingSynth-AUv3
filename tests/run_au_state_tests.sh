#!/bin/bash
# Build the iOS simulator framework and run the AUAudioUnit state restore checks.
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

DERIVED="${DERIVED_DATA:-/tmp/viking-au-state-tests}"
xcodebuild \
    -project "$ROOT/VK1/iOSAUInstrument/Viking.xcodeproj" \
    -scheme VikingFramework \
    -configuration Debug \
    -sdk iphonesimulator \
    -destination 'generic/platform=iOS Simulator' \
    -derivedDataPath "$DERIVED" \
    CODE_SIGNING_ALLOWED=NO \
    build >/tmp/viking_au_state_build.log

FRAMEWORK_DIR="$DERIVED/Build/Products/Debug-iphonesimulator"
if [ ! -d "$FRAMEWORK_DIR/VikingFramework.framework" ]; then
    echo "VikingFramework.framework was not found in $FRAMEWORK_DIR"
    exit 1
fi

xcrun --sdk iphonesimulator clang++ -std=c++17 -fobjc-arc -g \
    -isysroot "$(xcrun --sdk iphonesimulator --show-sdk-path)" \
    -mios-simulator-version-min=15.0 \
    -framework Foundation \
    -framework AudioToolbox \
    -framework AVFoundation \
    -F "$FRAMEWORK_DIR" \
    -framework VikingFramework \
    -I "$ROOT/VK1/iOSAUInstrument/VikingFramework" \
    -Wl,-rpath,"$FRAMEWORK_DIR" \
    "$ROOT/tests/au_state_restore_test.mm" \
    -o /tmp/viking_au_state_restore_test

DEVICE="${SIMULATOR_UDID:-}"
if [ -z "$DEVICE" ]; then
    DEVICE="$(xcrun simctl list devices booted | awk -F '[()]' '/Booted/ { print $2; exit }')"
fi
if [ -z "$DEVICE" ]; then
    echo "Boot an iOS simulator before running the AU state tests."
    exit 1
fi

SIMCTL_CHILD_DYLD_FRAMEWORK_PATH="$FRAMEWORK_DIR" \
    xcrun simctl spawn "$DEVICE" /tmp/viking_au_state_restore_test
