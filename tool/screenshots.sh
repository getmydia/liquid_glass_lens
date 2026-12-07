#!/usr/bin/env bash
#
# Regenerate the README images in doc/images/ from the lab (tool/lab) and the
# comparison app (tool/compare), headless.
#
#   tool/screenshots.sh           write doc/images/*.png
#   tool/screenshots.sh --check   render to a temporary directory and exit 1
#                                 when any image differs from the committed
#                                 one by more than 0 pixels at 1% fuzz
#
# Images:
#   <scene>-<theme>.png        scenes grid artwork panel in dark and light;
#                              osd and kit in dark only (see below)
#   kit-dark-<a11y>.png        the kit under Reduce Transparency and Increase
#                              Contrast
#
# No light osd: the OSD is video chrome and ignores LAB_THEME. No light kit:
# GlassButton's glass label and GlassDialog's Frosted secondary action are
# white whatever GlassTheme.foreground says, so the kit is dark-only for now
# (`LAB_THEME=light LAB_SCENE=kit` in the lab shows it).
#   compare-<library>.png      one glass panel per library, same backdrop
#   compare-sheet.png          every compare panel on one sheet
#
# Needs `flutter` on PATH; ImageMagick, xvfb-run and rsync come through
# `nix shell` when missing (see tool/render-lib.sh).
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
# shellcheck source=tool/render-lib.sh
. "$root/tool/render-lib.sh"

usage() { echo "Usage: tool/screenshots.sh [--check]" >&2; }

check=0
while [ $# -gt 0 ]; do
  case "$1" in
    --check) check=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

images="$root/doc/images"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/liquid_glass_lens/screenshots"
tree="$cache/tree"
raw="$cache/raw"
mkdir -p "$cache" "$raw"
if [ "$check" = 1 ]; then
  out="$(mktemp -d)"
  trap 'rm -rf "$out"' EXIT
else
  out="$images"
  mkdir -p "$out"
fi

# finish <raw png> <out png> [<crop geometry>]: optionally cropped, at most
# 1280 px wide, metadata stripped, maximum lossless compression.
finish() {
  local crop=()
  if [ -n "${3:-}" ]; then crop=(-crop "$3" +repage); fi
  im "$1" "${crop[@]}" -resize '1280x>' -strip -define png:compression-level=9 \
    -define png:exclude-chunks=date,time "$2"
}

# The kit scene's controls sit in its top half; the rest is backdrop.
kit_crop=1692x700+0+0

stage "$root" "$tree"
if ! build "$tree"; then
  echo "error: the lab does not build; see $tree/tool/lab/build.log" >&2
  exit 1
fi
if ! build_app "$tree/tool/compare"; then
  echo "error: the comparison app does not build; see $tree/tool/compare/build.log" >&2
  exit 1
fi

written=()

# Lab scenes.
for scene in grid artwork panel osd kit; do
  for theme in dark light; do
    case $scene-$theme in osd-light | kit-light) continue ;; esac
    crop=""
    [ "$scene" = kit ] && crop=$kit_crop
    render "$tree" "$scene" "$raw/$scene-$theme.png" LAB_THEME="$theme"
    finish "$raw/$scene-$theme.png" "$out/$scene-$theme.png" "$crop"
    written+=("$scene-$theme.png")
  done
done
for a11y in reduceTransparency increaseContrast; do
  render "$tree" kit "$raw/kit-dark-$a11y.png" LAB_A11Y="$a11y"
  finish "$raw/kit-dark-$a11y.png" "$out/kit-dark-$a11y.png" "$kit_crop"
  written+=("kit-dark-$a11y.png")
done

# Comparison panels. The caption carries the version locked in
# tool/compare/pubspec.lock.
locked() { # locked <package>: its version in the comparison app's lockfile
  awk -v pkg="  $1:" '
    $0 == pkg { found = 1; next }
    found && /^    version:/ { gsub(/"/, "", $2); print $2; exit }
  ' "$root/tool/compare/pubspec.lock"
}
compare_bin="$tree/tool/compare/build/linux/x64/release/bundle/liquid_glass_compare"
panels=(baseline liquid_glass_lens liquid_glass_renderer flutter_liquid_glass liquid_glass_kit glassmorphism)
for panel in "${panels[@]}"; do
  note=""
  case $panel in
    baseline) caption="Flutter BackdropFilter, blur sigma 20" ;;
    liquid_glass_lens) caption="liquid_glass_lens (this package)" ;;
    *) caption="$panel $(locked "$panel")" ;;
  esac
  case $panel in
    liquid_glass_renderer)
      note="FakeGlass fallback: no Flutter GPU on Linux, so no refraction" ;;
  esac
  render_bin "$compare_bin" "$raw/compare-$panel.png" \
    COMPARE_PANEL="$panel" COMPARE_CAPTION="$caption" COMPARE_NOTE="$note"
  finish "$raw/compare-$panel.png" "$out/compare-$panel.png"
  written+=("compare-$panel.png")
done
# Three panels a row, 8 px gutters.
row() { im "$@" -background '#101014' -splice 8x0 +append -chop 8x0 png:-; }
row "$raw/compare-baseline.png" "$raw/compare-liquid_glass_lens.png" \
  "$raw/compare-liquid_glass_renderer.png" >"$raw/sheet-1.png"
row "$raw/compare-flutter_liquid_glass.png" "$raw/compare-liquid_glass_kit.png" \
  "$raw/compare-glassmorphism.png" >"$raw/sheet-2.png"
im "$raw/sheet-1.png" "$raw/sheet-2.png" -background '#101014' -splice 0x8 \
  -append -chop 0x8 "$raw/compare-sheet.png"
finish "$raw/compare-sheet.png" "$out/compare-sheet.png"
written+=("compare-sheet.png")

if [ "$check" = 0 ]; then
  # Drop images this script no longer writes.
  for f in "$images"/*.png; do
    [ -e "$f" ] || continue
    keep=0
    for w in "${written[@]}"; do [ "$(basename "$f")" = "$w" ] && keep=1; done
    [ "$keep" = 1 ] || rm -f "$f"
  done
  echo "screenshots: wrote ${#written[@]} images to doc/images/"
  exit 0
fi

stale=0
for w in "${written[@]}"; do
  if [ ! -f "$images/$w" ]; then
    echo "  $w: missing from doc/images/"
    stale=1
    continue
  fi
  changed="$(changed_pixels "$images/$w" "$out/$w")"
  case $changed in
    0) ;;
    '' | *[!0-9.]*) echo "  $w: compare failed (${changed:-no output})"; stale=1 ;;
    *) echo "  $w: $changed pixels changed"; stale=1 ;;
  esac
done
for f in "$images"/*.png; do
  [ -e "$f" ] || continue
  keep=0
  for w in "${written[@]}"; do [ "$(basename "$f")" = "$w" ] && keep=1; done
  if [ "$keep" = 0 ]; then echo "  $(basename "$f"): no longer generated"; stale=1; fi
done
if [ "$stale" = 1 ]; then
  echo "error: doc/images/ is stale; run tool/screenshots.sh and commit the result" >&2
  exit 1
fi
echo "screenshots: all ${#written[@]} images match doc/images/"
