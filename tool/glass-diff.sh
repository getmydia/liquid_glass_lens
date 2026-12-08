#!/usr/bin/env bash
#
# Render the Liquid Glass lab (tool/lab) at a base ref and from the working
# tree, and write before / after / side-by-side / pixel-diff images per scene.
#
#   tool/glass-diff.sh [--base <ref>] [--out <dir>]
#
# --base  defaults to `git merge-base HEAD origin/main` when that ref exists,
#         else `main`.
# --out   defaults to build/glass-diff/ in the repository.
#
# Prints `<scene>: <N> pixels changed` per scene and exits non-zero when a
# build or render fails. Both sides render inside the pinned render
# environment (flake.nix), entered on its own through `nix develop`.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
# shellcheck source=tool/render-lib.sh
. "$root/tool/render-lib.sh"
enter_render_env "$root/tool/glass-diff.sh" "$@"
scenes=(grid artwork panel osd kit)
# The lab source file a scene needs, to tell a scene the base has never had.
scene_file() {
  case $1 in
    grid) echo main.dart ;;
    artwork | panel) echo artwork_scene.dart ;;
    osd) echo osd_scene.dart ;;
    kit) echo kit_scene.dart ;;
  esac
}

usage() { echo "Usage: tool/glass-diff.sh [--base <ref>] [--out <dir>]" >&2; }

base=""
out="$root/build/glass-diff"
while [ $# -gt 0 ]; do
  case "$1" in
    --base) base="${2:?--base needs a ref}"; shift 2 ;;
    --out) out="${2:?--out needs a directory}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done
if [ -z "$base" ]; then
  if git -C "$root" rev-parse --verify -q origin/main >/dev/null; then
    base="$(git -C "$root" merge-base HEAD origin/main)"
  else
    base=main
  fi
fi
base_sha="$(git -C "$root" rev-parse --verify "$base^{commit}")"
short="$(git -C "$root" rev-parse --short "$base_sha")"

cache="${XDG_CACHE_HOME:-$HOME/.cache}/liquid_glass_lens/glass-lab"
mkdir -p "$out" "$cache"
out="$(cd "$out" && pwd)"

tmp_wt="$(mktemp -d)"
cleanup() {
  git -C "$root" worktree remove --force "$tmp_wt" >/dev/null 2>&1 || true
  rm -rf "$tmp_wt"
  git -C "$root" worktree prune
}
trap cleanup EXIT

echo "glass-diff: base $short, after = working tree"

if ! git -C "$root" worktree add --detach "$tmp_wt" "$base_sha" >/dev/null 2>&1; then
  echo "error: could not create a worktree of $short" >&2
  exit 1
fi
if [ ! -f "$tmp_wt/tool/lab/pubspec.yaml" ]; then
  echo "error: $short has no tool/lab; nothing to compare against" >&2
  exit 1
fi

stage "$root" "$cache/after"
stage "$tmp_wt" "$cache/before"
if ! build "$cache/after"; then
  echo "error: the working-tree lab does not build; see $cache/after/tool/lab/build.log" >&2
  exit 1
fi
if ! build "$cache/before"; then
  echo "error: the base lab does not build; see $cache/before/tool/lab/build.log" >&2
  exit 1
fi

summary=()
compare_failed=0
for scene in "${scenes[@]}"; do
  rm -f "$out/$scene-diff.png"
  render "$cache/after" "$scene" "$out/$scene-after.png"
  if [ ! -f "$cache/before/tool/lab/lib/$(scene_file "$scene")" ]; then
    rm -f "$out/$scene-before.png" "$out/$scene-side.png"
    summary+=("$scene: new scene, no diff")
    continue
  fi
  render "$cache/before" "$scene" "$out/$scene-before.png"
  label "$out/$scene-before.png" "$cache/b.png" "before ($short, $scene)"
  label "$out/$scene-after.png" "$cache/a.png" "after (working tree, $scene)"
  im "$cache/b.png" "$cache/a.png" -bordercolor '#222' -border 8 +append \
    -resize 50% "$out/$scene-side.png"
  changed="$(changed_pixels "$out/$scene-before.png" "$out/$scene-after.png" \
    "$out/$scene-diff.png")"
  case $changed in
    '' | *[!0-9.]*)
      summary+=("$scene: compare failed (${changed:-no output})")
      compare_failed=1
      ;;
    *) summary+=("$scene: $changed pixels changed") ;;
  esac
done

echo
printf '  %s\n' "${summary[@]}"
echo
if [ "$compare_failed" = 1 ]; then
  echo "error: a comparison failed" >&2
  exit 1
fi
echo "Look at these:"
for scene in "${scenes[@]}"; do
  [ -f "$out/$scene-side.png" ] && echo "  $out/$scene-side.png"
done
echo "  $out/kit-after.png"
