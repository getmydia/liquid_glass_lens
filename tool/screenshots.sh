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
#   compare-<library>.png      one glass panel per library, same backdrop
#   compare-swiftui.png        the native reference: Apple's glass, captured
#                              on a Mac (see below)
#   compare-sheet.png          every compare panel on one sheet
#   compare-showcase.png       a BackdropFilter blur beside this package's
#                              lens at the same light blur (and, with a
#                              native capture, Apple's glass), each with a
#                              3x zoom of its top-left corner
#
# It also writes the two backdrops the native reference app draws over,
# tool/compare_native/Resources/{backdrop,stripes}.png, and --check compares
# those too. The native captures themselves,
# tool/compare_native/captures/{panel,showcase}.png, are inputs: written on a
# Mac by tool/compare_native/capture.sh and committed. This script only adds
# tool/compare's caption bar to them, so --check stays deterministic; when
# they are missing, the native panel and column are left out.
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
# Files outside doc/images/ that --check compares: <path in the repo> pairs
# with the render under $out.
extra_written=()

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

# Comparison panels. The caption carries the version locked in
# tool/compare/pubspec.lock.
locked() { # locked <package>: its version in the comparison app's lockfile
  awk -v pkg="  $1:" '
    $0 == pkg { found = 1; next }
    found && /^    version:/ { gsub(/"/, "", $2); print $2; exit }
  ' "$root/tool/compare/pubspec.lock"
}
compare_bin="$tree/tool/compare/build/linux/x64/release/bundle/liquid_glass_compare"

# The native reference's backdrops: the capture windows of both scenes with
# no panel, at full resolution.
native="tool/compare_native"
native_out="$root/$native/Resources"
[ "$check" = 1 ] && native_out="$out/native"
mkdir -p "$native_out"
for panel in backdrop showcase_backdrop; do
  case $panel in
    backdrop) name=backdrop.png; window=400x280+0+0; logical=400 ;;
    showcase_backdrop) name=stripes.png; window=480x320+0+0; logical=480 ;;
  esac
  render_bin "$compare_bin" "$raw/compare-$panel.png" \
    COMPARE_PANEL="$panel" COMPARE_CAPTION="" COMPARE_NOTE=""
  s="$(scale_of "$raw/compare-$panel.png" "$logical")"
  im "$raw/compare-$panel.png" -crop "$(geo "$window" "$s")" +repage -strip \
    -define png:compression-level=9 -define png:exclude-chunks=date,time \
    "$native_out/$name"
  extra_written+=("$native/Resources/$name" "native/$name")
done
# The committed native captures, when there are any.
native_panel="$tree/$native/captures/panel.png"
native_showcase="$tree/$native/captures/showcase.png"
panels=(baseline liquid_glass_lens liquid_glass_renderer flutter_liquid_glass liquid_glass_kit glassmorphism)
[ -f "$native_panel" ] && panels+=(swiftui)
for panel in "${panels[@]}"; do
  note=""
  image=""
  name="$panel"
  case $panel in
    baseline) caption="Flutter BackdropFilter, blur sigma 20" ;;
    liquid_glass_lens) caption="liquid_glass_lens (this package)" ;;
    swiftui)
      caption="SwiftUI glassEffect(.regular), macOS"
      name=native
      image="$native_panel" ;;
    *) caption="$panel $(locked "$panel")" ;;
  esac
  case $panel in
    liquid_glass_renderer)
      note="FakeGlass fallback: no Flutter GPU on Linux, so no refraction" ;;
    swiftui)
      note="Native reference, not a Flutter library: captured on a Mac" ;;
  esac
  render_bin "$compare_bin" "$raw/compare-$panel.png" \
    COMPARE_PANEL="$name" COMPARE_CAPTION="$caption" COMPARE_NOTE="$note" \
    COMPARE_IMAGE="$image"
  finish "$raw/compare-$panel.png" "$out/compare-$panel.png"
  written+=("compare-$panel.png")
done
# Three panels a row, 8 px gutters; with the native reference, four on the
# first row (the two references and this package first) and three below,
# centred.
row() { im "$@" -background '#101014' -splice 8x0 +append -chop 8x0 png:-; }
if [ -f "$native_panel" ]; then
  row "$raw/compare-baseline.png" "$raw/compare-swiftui.png" \
    "$raw/compare-liquid_glass_lens.png" \
    "$raw/compare-liquid_glass_renderer.png" >"$raw/sheet-1.png"
  row "$raw/compare-flutter_liquid_glass.png" \
    "$raw/compare-liquid_glass_kit.png" \
    "$raw/compare-glassmorphism.png" >"$raw/sheet-2.png"
  im "$raw/sheet-2.png" -background '#101014' -gravity center -extent \
    "$(im "$raw/sheet-1.png" -format '%w' info:)x$(im "$raw/sheet-2.png" -format '%h' info:)" \
    "$raw/sheet-2.png"
else
  row "$raw/compare-baseline.png" "$raw/compare-liquid_glass_lens.png" \
    "$raw/compare-liquid_glass_renderer.png" >"$raw/sheet-1.png"
  row "$raw/compare-flutter_liquid_glass.png" "$raw/compare-liquid_glass_kit.png" \
    "$raw/compare-glassmorphism.png" >"$raw/sheet-2.png"
fi
im "$raw/sheet-1.png" "$raw/sheet-2.png" -background '#101014' -splice 0x8 \
  -append -chop 0x8 "$raw/compare-sheet.png"
finish "$raw/compare-sheet.png" "$out/compare-sheet.png"
written+=("compare-sheet.png")

# The showcase pair. Each raw render is a 480x320 capture over a 48 px
# caption (logical pixels), assembled at logical size; the panel's top-left
# corner (160x100 from 40,30) is zoomed to 3x logical from the full-resolution
# render, so the bent stripes and the rim read at README width.
showcase=(showcase_blur showcase_lens)
[ -f "$native_showcase" ] && showcase+=(showcase_native)
for panel in "${showcase[@]}"; do
  image=""
  case $panel in
    showcase_blur) caption="Flutter BackdropFilter, blur sigma 4" ;;
    showcase_lens) caption="liquid_glass_lens: lens profile, low blur" ;;
    showcase_native)
      caption="SwiftUI glassEffect(.clear), macOS (native reference)"
      image="$native_showcase" ;;
  esac
  render_bin "$compare_bin" "$raw/compare-$panel.png" \
    COMPARE_PANEL="$panel" COMPARE_CAPTION="$caption" COMPARE_NOTE="" \
    COMPARE_IMAGE="$image"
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
columns=()
for panel in "${showcase[@]}"; do columns+=("$raw/$panel-column.png"); done
beside "$raw/compare-showcase.png" "${columns[@]}"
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
  echo "screenshots: wrote ${#written[@]} images to doc/images/ and $((${#extra_written[@]} / 2)) to $native/Resources/"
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
for ((i = 0; i < ${#extra_written[@]}; i += 2)); do
  committed="$root/${extra_written[i]}"
  if [ ! -f "$committed" ]; then
    echo "  ${extra_written[i]}: missing"
    stale=1
    continue
  fi
  changed="$(changed_pixels "$committed" "$out/${extra_written[i + 1]}")"
  case $changed in
    0) ;;
    '' | *[!0-9.]*) echo "  ${extra_written[i]}: compare failed (${changed:-no output})"; stale=1 ;;
    *) echo "  ${extra_written[i]}: $changed pixels changed"; stale=1 ;;
  esac
done
if [ "$stale" = 1 ]; then
  echo "error: doc/images/ is stale; run tool/screenshots.sh and commit the result" >&2
  exit 1
fi
echo "screenshots: all ${#written[@]} images match doc/images/, and both native backdrops match"
