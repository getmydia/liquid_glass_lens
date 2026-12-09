#!/usr/bin/env bash
#
# Capture the native reference on macOS: SwiftUI's own glass controls in a
# 430x800-point window (the CompareNativeMac target), one PNG per scene. Runs
# on a Mac with macOS 26 or later, Xcode 26 and xcodegen; no device and no
# signing team (the app is ad-hoc signed and runs only here).
#
#   tool/compare_native/capture-mac.sh             build, then capture both
#   tool/compare_native/capture-mac.sh --no-build  reuse the last build
#
# Writes captures/mac-kit.png, captures/mac-backdrops.png and
# captures/mac-calibration.png at the display's scale (2x on a Retina
# screen), the window only, without its shadow, converted from the display's
# profile to sRGB so their colours compare with the lab's. The
# first run asks for Screen Recording permission for the terminal (or the
# agent) running it: grant it, then run again.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$(uname -s)" != Darwin ]; then
  echo "error: capture-mac.sh runs on macOS only" >&2
  exit 1
fi
cd "$here"
app=.build/derived/Build/Products/Release/CompareNativeMac.app

if [ "${1:-}" != --no-build ]; then
  mkdir -p .build
  xcodegen generate --quiet --spec project.yml
  xcodebuild -quiet -project CompareNative.xcodeproj \
    -scheme CompareNativeMac -configuration Release \
    -destination 'platform=macOS' -derivedDataPath .build/derived build
fi

mkdir -p captures
for scene in kit backdrops calibration lens; do
  idfile="$(mktemp)"
  rm -f "$idfile"
  args=(-windowIdFile "$idfile")
  [ "$scene" = kit ] || args+=("-$scene")
  pkill -x CompareNativeMac 2>/dev/null || true
  open -n "$app" --args "${args[@]}"
  for _ in $(seq 1 20); do
    [ -s "$idfile" ] && break
    sleep 0.5
  done
  if [ ! -s "$idfile" ]; then
    echo "error: CompareNativeMac reported no window for $scene" >&2
    exit 1
  fi
  out="captures/mac-$scene.png"
  # -o: no window shadow; -x: no sound; -l: that window only.
  screencapture -o -x -l "$(cat "$idfile")" "$out"
  # screencapture tags the PNG with the display's profile; match to sRGB.
  sips --matchTo "/System/Library/ColorSync/Profiles/sRGB Profile.icc" "$out" >/dev/null
  pkill -x CompareNativeMac 2>/dev/null || true
  rm -f "$idfile"
  width=$(sips -g pixelWidth "$out" | awk '/pixelWidth/ { print $2 }')
  # screencapture records at the scale of the display the window opened on;
  # the fits in fit/ read 2x pixels.
  if [ "$width" -lt 860 ]; then
    echo "capture: $out is $width px wide, not 860: the window opened on a 1x display." >&2
    echo "capture: make a Retina display the main display and run again." >&2
    exit 1
  fi
  echo "capture: wrote $out ($width px wide)"
done
