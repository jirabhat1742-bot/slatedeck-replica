#!/usr/bin/env bash
# Run SlateDeck on an iOS Simulator — no paid Apple Developer account needed.
#
# What it does:
#   1. Generates the Xcode project with XcodeGen
#   2. Builds for the iOS Simulator with code signing OFF
#      (CODE_SIGNING_ALLOWED=NO), so no Team ID / certificate is required
#   3. Picks an available simulator (creates "SlateDeck iPhone" if needed)
#   4. Boots it, installs the app, and launches it
#
# Requirements (Mac only):
#   - Xcode installed (free from the App Store, any Apple ID works)
#   - XcodeGen:  brew install xcodegen
#   - Homebrew is NOT required by this script beyond installing XcodeGen
#
# Usage:
#   ./scripts/run-simulator.sh              # build + install + launch
#   ./scripts/run-simulator.sh --device "iPhone 16"   # specific simulator
#   ./scripts/run-simulator.sh --no-launch  # build + install only
#
# Notes:
#   - The simulator shows the PHONE screen (PhoneControlView) only.
#     The external-display desktop needs a physical iPhone + USB-C/HDMI
#     adapter — the simulator cannot emulate a second display.
#   - If Xcode is missing, install it free from the App Store and run
#     `sudo xcode-select -s /Applications/Xcode.app` once.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DERIVED_DATA="$PROJECT_DIR/build-simulator"
APP_PATH="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/SlateDeck.app"
DEVICE_NAME=""
LAUNCH=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --device) DEVICE_NAME="$2"; shift 2 ;;
    --no-launch) LAUNCH=0; shift ;;
    -h|--help)
      echo "Usage: $0 [--device NAME] [--no-launch]"
      exit 0
      ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

echo "==> Checking prerequisites"
if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "ERROR: xcodebuild not found. Install Xcode (free) from the App Store." >&2
  exit 1
fi
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "ERROR: xcodegen not found. Install it with: brew install xcodegen" >&2
  exit 1
fi

echo "==> Generating Xcode project"
(cd "$PROJECT_DIR" && xcodegen generate --spec project.yml)

echo "==> Building for iOS Simulator (signing OFF — no account needed)"
xcodebuild \
  -project "$PROJECT_DIR/SlateDeck.xcodeproj" \
  -scheme SlateDeck \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  build

if [[ ! -d "$APP_PATH" ]]; then
  echo "ERROR: built app not found at $APP_PATH" >&2
  exit 1
fi
echo "==> Built: $APP_PATH"

echo "==> Picking a simulator device"
if [[ -z "$DEVICE_NAME" ]]; then
  # Prefer an existing iPhone simulator; fall back to creating one.
  DEVICE_NAME="$(xcrun simctl list devices available | grep -oE 'iPhone [0-9][^ (]*' | head -n 1 || true)"
fi

if [[ -z "$DEVICE_NAME" ]]; then
  echo "No iPhone simulator found — creating 'SlateDeck iPhone'..."
  RUNTIME="$(xcrun simctl list runtimes | grep -oE 'com\.apple\.CoreSimulator\.SimRuntime\.iOS-[0-9-]+' | tail -n 1)"
  DEVTYPE="$(xcrun simctl list devicetypes | grep -oE 'com\.apple\.CoreSimulator\.SimDeviceType\.iPhone-[0-9A-Za-z-]+' | grep -E 'iPhone-(16|15|14)' | head -n 1)"
  DEVICE_NAME="SlateDeck iPhone"
  xcrun simctl create "$DEVICE_NAME" "$DEVTYPE" "$RUNTIME"
fi

DEVICE_ID="$(xcrun simctl list devices available | grep "$DEVICE_NAME" | grep -oE '[0-9A-F-]{36}' | head -n 1)"
if [[ -z "$DEVICE_ID" ]]; then
  echo "ERROR: could not find simulator '$DEVICE_NAME'" >&2
  xcrun simctl list devices available >&2
  exit 1
fi
echo "==> Device: $DEVICE_NAME ($DEVICE_ID)"

echo "==> Booting simulator (safe to re-run)"
xcrun simctl boot "$DEVICE_ID" 2>/dev/null || true
open -a Simulator --args -CurrentDeviceUDID "$DEVICE_ID" || true

echo "==> Installing SlateDeck"
xcrun simctl install "$DEVICE_ID" "$APP_PATH"

if [[ "$LAUNCH" -eq 1 ]]; then
  echo "==> Launching SlateDeck"
  xcrun simctl launch "$DEVICE_ID" com.slatedeck.SlateDeck
fi

echo
echo "Done. SlateDeck is running in the Simulator (phone screen)."
echo "Trackpad, scale/FPS controls and Add Window work in the simulator."
echo "The external-display desktop requires a physical iPhone + display."
