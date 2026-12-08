#!/usr/bin/env bash
#
# Regenerate the README images in doc/images/ from the lab (tool/lab) and the
# comparison app (tool/compare), headless.
#
#   tool/screenshots.sh           write doc/images/*.png
#   tool/screenshots.sh --check   render to a temporary directory and exit 1
#                                 when any image differs from the committed
#                                 one by more than 0 pixels at 1% fuzz;
#                                 SCREENSHOTS_CHECK_DIR=<dir> keeps the
#                                 renders there
#
# Images:
#   hero.png                   the README hero (LAB_SCENE=hero), cropped
#   <scene>-<theme>.png        scenes grid artwork panel kit in dark and
#                              light; osd in dark only (the OSD is video
#                              chrome and ignores LAB_THEME)
#   accessibility.png          the liquid half of the kit, three columns:
#                              default, Reduce Transparency, Increase Contrast
#   compare-<library>.png      the same glass controls per library, same
#                              backdrop
#   compare-sheet.png          every library's controls on one sheet
#   compare-controls.png       the liquid kit at the iPhone app's positions
#                              (LAB_SCENE=kit_phone) beside Apple's own
#                              glass controls, captured on an iPhone (see
#                              below); both are the same 430x620 crop, with
#                              the dialog and menu stacked over the stripes
#   compare-showcase.png       a BackdropFilter blur beside this package's
#                              lens at the same light blur, each with a 3x
#                              zoom of its top-left corner
#
# It also writes the backdrop the native reference app draws over,
# tool/compare_native/Resources/kit.png (the lab's kit_backdrop scene), and
# --check compares it too. The native capture itself,
# tool/compare_native/captures/kit.png, is an input: written on an iPhone by
# tool/compare_native/capture.sh and committed. This script only crops and
# captions it, so --check stays deterministic; without it,
# compare-controls.png is left out.
#
# Every lab render runs with LAB_CLEAN=1 (no sample tags or shader toggle;
# tool/glass-diff.sh leaves it unset), and every lab and comparison render
# must log `shaderFilters=true` and `lensShader=true`, so a frosted fallback
# can never ship captioned as the lens.
#
# Runs inside the pinned render environment (flake.nix), which it enters on
# its own through `nix develop`, so --check holds on any x86_64 Linux machine
# with nix. See enter_render_env in tool/render-lib.sh.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
# shellcheck source=tool/render-lib.sh
. "$root/tool/render-lib.sh"
enter_render_env "$root/tool/screenshots.sh" "$@"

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
if [ "$check" = 1 ] && [ -n "${SCREENSHOTS_CHECK_DIR:-}" ]; then
  # Keep the --check renders (CI uploads them when the check fails).
  out="$SCREENSHOTS_CHECK_DIR"
  mkdir -p "$out"
elif [ "$check" = 1 ]; then
  out="$(mktemp -d)"
  trap 'rm -rf "$out"' EXIT
else
  out="$images"
  mkdir -p "$out"
fi

# finish <raw png> <out png> [<crop geometry>]: optionally cropped, at most
# 1280 px wide, metadata stripped, maximum lossless compression.
finish() {
  local crop_args=()
  if [ -n "${3:-}" ]; then crop_args=(-crop "$3" +repage); fi
  im "$1" "${crop_args[@]}" -resize '1280x>' -strip -define png:compression-level=9 \
    -define png:exclude-chunks=date,time "$2"
}

# Crops are in logical pixels: the lab window is 1280x720 and the comparison
# window 480x368, and render_bin renders at a device pixel ratio of 2. `geo`
# scales one to the render it applies to.
#
# The kit scene's controls sit in its top half; the rest is backdrop.
kit_crop=1280x660+0+0
# The liquid half of the kit, from the top of its backdrop band: the
# "liquid: true" header above it would be cut off under the caption bar.
kit_liquid_crop=560x630+0+40
# The hero's content; the rest of the window is empty ground.
hero_crop=1280x672+0+0

# scale_of <png> <logical width>: the render's device pixel ratio.
scale_of() { echo $(($(im "$1" -format '%w' info:) / $2)); }
# geo <WxH+X+Y> <scale>: the geometry times the scale.
geo() {
  local w h x y
  IFS='x+' read -r w h x y <<<"$1"
  echo "$((w * $2))x$((h * $2))+$((x * $2))+$((y * $2))"
}

# caption <in> <out> <text>: a caption bar above the image.
caption() {
  im "$1" -gravity north -background '#1C1C20' -fill white -pointsize 26 \
    -splice 0x48 -annotate +0+10 "$3" "$2"
}
# beside <out> <in...>: the images left to right, 8 px gutters.
beside() {
  local out=$1
  shift
  im "$@" -background '#101014' -splice 8x0 +append -chop 8x0 "$out"
}

render_require_lens=1

stage "$root" "$tree"
if ! build "$tree"; then
  echo "error: the lab does not build; see $tree/tool/lab/build.log" >&2
  tail -n 60 "$tree/tool/lab/build.log" >&2 || true
  exit 1
fi
if ! build_app "$tree/tool/compare"; then
  echo "error: the comparison app does not build; see $tree/tool/compare/build.log" >&2
  tail -n 60 "$tree/tool/compare/build.log" >&2 || true
  exit 1
fi

written=()

# The hero.
render "$tree" hero "$raw/hero.png" LAB_CLEAN=1
lab_scale="$(scale_of "$raw/hero.png" 1280)"
finish "$raw/hero.png" "$out/hero.png" "$(geo "$hero_crop" "$lab_scale")"
written+=("hero.png")

# Lab scenes.
for scene in grid artwork panel osd kit; do
  for theme in dark light; do
    case $scene-$theme in osd-light) continue ;; esac
    crop=""
    [ "$scene" = kit ] && crop="$(geo "$kit_crop" "$lab_scale")"
    render "$tree" "$scene" "$raw/$scene-$theme.png" LAB_THEME="$theme" \
      LAB_CLEAN=1
    finish "$raw/$scene-$theme.png" "$out/$scene-$theme.png" "$crop"
    written+=("$scene-$theme.png")
  done
done

# Accessibility: the liquid half of the dark kit, default and each setting.
a11y_columns=()
for a11y in none reduceTransparency increaseContrast; do
  case $a11y in
    none) src="$raw/kit-dark.png"; title="Default" ;;
    reduceTransparency) title="Reduce Transparency" ;;
    increaseContrast) title="Increase Contrast" ;;
  esac
  if [ "$a11y" != none ]; then
    src="$raw/kit-dark-$a11y.png"
    render "$tree" kit "$src" LAB_A11Y="$a11y" LAB_CLEAN=1
  fi
  # Cropped back to logical size, so the caption bar is in proportion.
  im "$src" -crop "$(geo "$kit_liquid_crop" "$lab_scale")" +repage \
    -resize "${kit_liquid_crop%%+*}" "$raw/a11y-$a11y.png"
  caption "$raw/a11y-$a11y.png" "$raw/a11y-$a11y.png" "$title"
  a11y_columns+=("$raw/a11y-$a11y.png")
done
beside "$raw/accessibility.png" "${a11y_columns[@]}"
finish "$raw/accessibility.png" "$out/accessibility.png"
written+=("accessibility.png")

# The native reference: Apple's glass controls (tool/compare_native) beside
# the lab's kit_phone scene, the liquid kit at the app's positions. Both are
# cropped to the same logical 430x620+0+40, from the top of the backdrop band,
# so each side has the same width and layout, the dialog and menu stacked
# over the same stripes. The app draws over the kit's left column with no
# controls, at full resolution.
native="tool/compare_native"
native_out="$root/$native/Resources"
[ "$check" = 1 ] && native_out="$out/native"
mkdir -p "$native_out"
render "$tree" kit_backdrop "$raw/kit-backdrop.png" LAB_CLEAN=1
im "$raw/kit-backdrop.png" -crop "$(geo 640x660+0+0 "$lab_scale")" +repage \
  -strip -define png:compression-level=9 -define png:exclude-chunks=date,time \
  "$native_out/kit.png"
native_kit="$tree/$native/captures/kit.png"
if [ -f "$native_kit" ]; then
  # The iPhone capture is 3x and 430 points wide; its scene starts at the
  # screen's top-left corner, so the same logical crop applies to both.
  controls_crop=430x620+0+40
  native_crop=430x620+0+40
  render "$tree" kit_phone "$raw/kit-phone.png" LAB_CLEAN=1
  im "$raw/kit-phone.png" -crop "$(geo "$controls_crop" "$lab_scale")" +repage \
    -resize "${controls_crop%%+*}" "$raw/controls-lens.png"
  caption "$raw/controls-lens.png" "$raw/controls-lens.png" \
    "liquid_glass_lens, Linux (Impeller)"
  im "$native_kit" -crop "$(geo "$native_crop" 3)" +repage -depth 8 \
    -resize "${native_crop%%+*}" "$raw/controls-native.png"
  caption "$raw/controls-native.png" "$raw/controls-native.png" \
    "SwiftUI, iOS (native reference)"
  beside "$raw/compare-controls.png" "$raw/controls-lens.png" \
    "$raw/controls-native.png"
  finish "$raw/compare-controls.png" "$out/compare-controls.png"
  written+=("compare-controls.png")
fi

# Comparison controls. The caption carries the version locked in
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
      note="No buttons: glass shapes. FakeGlass: no Flutter GPU on Linux" ;;
    glassmorphism)
      note="No buttons: containers at button size" ;;
  esac
  render_bin "$compare_bin" "$raw/compare-$panel.png" \
    COMPARE_PANEL="$panel" COMPARE_CAPTION="$caption" COMPARE_NOTE="$note"
  finish "$raw/compare-$panel.png" "$out/compare-$panel.png"
  written+=("compare-$panel.png")
done
# Three libraries a row, 8 px gutters.
row() { im "$@" -background '#101014' -splice 8x0 +append -chop 8x0 png:-; }
row "$raw/compare-baseline.png" "$raw/compare-liquid_glass_lens.png" \
  "$raw/compare-liquid_glass_renderer.png" >"$raw/sheet-1.png"
row "$raw/compare-flutter_liquid_glass.png" "$raw/compare-liquid_glass_kit.png" \
  "$raw/compare-glassmorphism.png" >"$raw/sheet-2.png"
im "$raw/sheet-1.png" "$raw/sheet-2.png" -background '#101014' -splice 0x8 \
  -append -chop 0x8 "$raw/compare-sheet.png"
finish "$raw/compare-sheet.png" "$out/compare-sheet.png"
written+=("compare-sheet.png")

# The showcase pair. Each raw render is a 480x320 capture over a 48 px
# caption (logical pixels), assembled at logical size; the panel's top-left
# corner (160x100 from 40,30) is zoomed to 3x logical from the full-resolution
# render, so the bent stripes and the rim read at README width.
for panel in showcase_blur showcase_lens; do
  case $panel in
    showcase_blur) caption="Flutter BackdropFilter, blur sigma 4" ;;
    showcase_lens) caption="liquid_glass_lens: lens profile, low blur" ;;
  esac
  render_bin "$compare_bin" "$raw/compare-$panel.png" \
    COMPARE_PANEL="$panel" COMPARE_CAPTION="$caption" COMPARE_NOTE=""
  s="$(scale_of "$raw/compare-$panel.png" 480)"
  im "$raw/compare-$panel.png" -crop "$(geo 480x320+0+0 "$s")" +repage \
    -resize 480x320 "$raw/$panel-capture.png"
  im "$raw/compare-$panel.png" -crop "$(geo 480x48+0+320 "$s")" +repage \
    -resize 480x48 "$raw/$panel-caption.png"
  im "$raw/compare-$panel.png" -crop "$(geo 160x100+40+30 "$s")" +repage \
    -resize '480x300!' -gravity southwest -fill '#000000A0' \
    -draw 'rectangle 0,272 196,300' -fill white -pointsize 16 \
    -annotate +8+6 'top-left corner, 3x' "$raw/$panel-zoom.png"
  im "$raw/$panel-capture.png" "$raw/$panel-zoom.png" \
    "$raw/$panel-caption.png" -background '#101014' -splice 0x4 -append \
    -chop 0x4 "$raw/$panel-column.png"
done
beside "$raw/compare-showcase.png" "$raw/showcase_blur-column.png" \
  "$raw/showcase_lens-column.png"
finish "$raw/compare-showcase.png" "$out/compare-showcase.png"
written+=("compare-showcase.png")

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
changed="$(changed_pixels "$root/$native/Resources/kit.png" "$native_out/kit.png")"
if [ "$changed" != 0 ]; then
  echo "  $native/Resources/kit.png: ${changed:-compare failed} pixels changed"
  stale=1
fi
if [ "$stale" = 1 ]; then
  echo "error: doc/images/ is stale; run tool/screenshots.sh and commit the result" >&2
  exit 1
fi
echo "screenshots: all ${#written[@]} images match doc/images/"
