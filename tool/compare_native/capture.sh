#!/usr/bin/env bash
#
# Capture the native reference panels on a Mac: Apple's own glass (SwiftUI
# glassEffect) over the same backdrops as tool/compare. macOS 26 or later,
# with Xcode.
#
#   tool/compare_native/capture.sh
#
# Writes, at the display's scale (2x on a Retina display, like the Linux
# renders):
#
#   tool/compare_native/captures/panel.png      glassEffect(.regular) over
#                                               the artwork backdrop, 800x560
#   tool/compare_native/captures/showcase.png   glassEffect(.clear) over the
#                                               stripes, 960x640
#
# Commit both, then run tool/screenshots.sh on Linux: it adds tool/compare's
# caption bar and writes doc/images/compare-swiftui.png, the native panel on
# compare-sheet.png and the third column of compare-showcase.png. The
# captures are inputs there, never re-rendered, so its --check stays
# deterministic.
#
# The backdrops come from Resources/, which tool/screenshots.sh renders
# through tool/compare (panels backdrop and showcase_backdrop).
#
# The app captures its own on-screen window with ScreenCaptureKit, which
# needs Screen Recording permission. On the first run macOS lists
# CompareNative in System Settings > Privacy & Security > Screen Recording
# and the script stops; allow it there and run the script again. An ad-hoc
# signature changes with every build and macOS then asks again; set
# CODESIGN_IDENTITY to a signing identity (`security find-identity -p
# codesigning`) to keep the permission across builds. The display must be
# awake and unlocked: the script keeps it awake while it runs.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$(uname -s)" != Darwin ]; then
  echo "error: capture.sh runs on macOS only" >&2
  exit 1
fi

cd "$here"
swift build -c release
app="$here/.build/CompareNative.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$(swift build -c release --show-bin-path)/CompareNative" "$app/Contents/MacOS/"
cat >"$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>CompareNative</string>
  <key>CFBundleIdentifier</key><string>io.github.getmydia.liquid-glass-lens.compare-native</string>
  <key>CFBundleName</key><string>CompareNative</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>26.0</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign "${CODESIGN_IDENTITY:--}" "$app"

# Keep the display awake while capturing.
caffeinate -d -u -t 60 &
awake=$!
trap 'kill "$awake" 2>/dev/null || true' EXIT

mkdir -p captures
log="$here/.build/capture.log"
# shot <scene> <glass> <backdrop> <out> <width> <height>
shot() {
  local out="$here/captures/$4"
  rm -f "$out" "$log"
  open -n -W --stdout "$log" --stderr "$log" "$app" \
    --args "$1" "$2" "$here/Resources/$3" "$out"
  cat "$log" 2>/dev/null || true
  if [ ! -s "$out" ]; then
    echo "error: no capture for $1; see the message above" >&2
    exit 1
  fi
  local size
  size="$(sips -g pixelWidth -g pixelHeight "$out" | awk '/pixel/ { printf "%s ", $2 }')"
  if [ "$size" != "$5 $6 " ]; then
    echo "error: $4 is ${size% }, not $5 $6 (is the display at 2x?)" >&2
    exit 1
  fi
}
shot panel regular backdrop.png panel.png 800 560
shot showcase clear stripes.png showcase.png 960 640
echo "capture: wrote captures/panel.png and captures/showcase.png on macOS $(sw_vers -productVersion)"
