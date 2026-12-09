#!/usr/bin/env bash
#
# Capture the native reference on an iPhone: Apple's own glass controls
# (SwiftUI's glass button styles, Slider and glassEffect) over the kit scene's
# backdrop. Runs on a Mac with Xcode 26 or later and xcodegen, with an iPhone
# on iOS 26 or later connected, paired, unlocked and in Developer Mode.
#
#   DEVELOPMENT_TEAM=<team id> tool/compare_native/capture.sh
#   tool/compare_native/capture.sh --no-build    reuse the installed app
#   SCENE=backdrops tool/compare_native/capture.sh   seven backdrops, to backdrops.png
#   SCENE=calibration, lens or blur                  the fit scenes (fit/README.md)
#
# DEVICE=<udid or name> picks the iPhone; the default is the first connected
# physical device devicectl lists. The build signs for the device, so run it
# where the login keychain is unlocked (a Terminal on the Mac, not an SSH
# session); --no-build only launches the app and copies the file, and works
# from anywhere.
#
# Writes tool/compare_native/captures/kit.png: the app snapshots its own
# window at the screen's scale (3x on current iPhones) into its Documents
# folder, and the script copies it off the device. The phone must be at
# least 430 points wide (a Pro Max or Plus) for the crop tool/screenshots.sh
# takes. Commit it, then run tool/screenshots.sh on Linux: it writes
# doc/images/compare-controls.png, the liquid half of the kit beside it. The
# capture is an input there, never re-rendered, so its --check stays
# deterministic.
#
# The backdrop is Resources/kit.png, which tool/screenshots.sh renders from
# the lab's kit_backdrop scene.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bundle=io.github.getmydia.liquid-glass-lens.compare-native
if [ "$(uname -s)" != Darwin ]; then
  echo "error: capture.sh runs on macOS only" >&2
  exit 1
fi
cd "$here"

# The identifier column: a UDID for a physical device, whatever its name.
device="${DEVICE:-$(xcrun devicectl list devices 2>/dev/null |
  awk '/physical/ && /connected|available/ && !/unavailable/ {
    for (i = 1; i <= NF; i++) if ($i ~ /^[0-9A-F]{8}-[0-9A-F]+$/) { print $i; exit }
  }')}"
if [ -z "$device" ]; then
  echo "error: no paired iPhone; connect one or set DEVICE" >&2
  exit 1
fi

if [ "${1:-}" != --no-build ]; then
  : "${DEVELOPMENT_TEAM:?set DEVELOPMENT_TEAM to your Apple team ID}"
  mkdir -p .build
  xcodegen generate --quiet --spec project.yml
  xcodebuild -quiet -project CompareNative.xcodeproj \
    -scheme CompareNative -configuration Release \
    -destination "id=$device" -derivedDataPath .build/derived \
    -allowProvisioningUpdates DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" build
  xcrun devicectl device install app --device "$device" \
    .build/derived/Build/Products/Release-iphoneos/CompareNative.app >/dev/null
fi

mkdir -p captures
scene="${SCENE:-kit}"
case "$scene" in
  kit) launch_args=() ;;
  backdrops) launch_args=(-backdrops) ;;
  calibration) launch_args=(-calibration) ;;
  lens) launch_args=(-lens) ;;
  blur) launch_args=(-blur) ;;
  slider) launch_args=(-slider) ;;
  *) echo "error: SCENE is kit, backdrops, calibration, lens, blur or slider" >&2; exit 1 ;;
esac
out="$here/captures/$scene.png"
rm -f "$out"
xcrun devicectl device process launch --device "$device" \
  --terminate-existing "$bundle" -- ${launch_args[@]+"${launch_args[@]}"} >/dev/null
# The app writes its snapshot two seconds after launch.
for _ in 1 2 3 4 5 6 7 8 9 10; do
  sleep 2
  xcrun devicectl device copy from --device "$device" \
    --domain-type appDataContainer --domain-identifier "$bundle" \
    --source "Documents/$scene.png" --destination "$out" >/dev/null 2>&1 && break
done
if [ ! -s "$out" ]; then
  echo "error: no capture; is the iPhone unlocked?" >&2
  exit 1
fi
width="$(sips -g pixelWidth "$out" | awk '/pixelWidth/ { print $2 }')"
if [ "$width" -lt 1290 ]; then
  echo "error: $scene.png is $width px wide; screenshots.sh needs 430 points at 3x" >&2
  exit 1
fi
echo "capture: wrote captures/$scene.png ($width px wide) from $device"

# The slider scene also needs a finger: hold each slider's knob still for two
# seconds, top to bottom, and the app snapshots each hold.
if [ "$scene" = slider ]; then
  for row in 0 1 2 3; do
    held="$here/captures/slider-held-$row.png"
    rm -f "$held"
    echo "capture: press and HOLD the knob of slider $((row + 1)) of 4 (from the top) for two seconds"
    for _ in $(seq 60); do
      sleep 2
      xcrun devicectl device copy from --device "$device" \
        --domain-type appDataContainer --domain-identifier "$bundle" \
        --source "Documents/slider-held-$row.png" --destination "$held" >/dev/null 2>&1 && break
    done
    [ -s "$held" ] || { echo "error: no capture of slider $((row + 1)) held" >&2; exit 1; }
    echo "capture: wrote captures/slider-held-$row.png"
  done
fi
