# Shared helpers for the scripts that render a Flutter Linux bundle headless
# and post-process the PNG: tool/glass-diff.sh, tool/screenshots.sh.
#
# Source it; it defines functions and one variable (extra_ld) and runs
# nothing. Needs `flutter` on PATH for build_app. `magick` (or ImageMagick 6's
# `convert`/`compare`), `xvfb-run` and `rsync` come through `nix shell` when
# missing, so a machine without nix needs them installed.

# with_tool <binary> <nixpkgs attr> <command...>: run the command, through
# `nix shell` when the binary is not on PATH.
with_tool() {
  local bin=$1 pkg=$2
  shift 2
  if command -v "$bin" >/dev/null 2>&1; then
    "$@"
  else
    nix shell "nixpkgs#$pkg" -c "$@"
  fi
}

# im <args...>: ImageMagick 7 syntax (`im compare ...` for compare). Falls
# back to ImageMagick 6's `convert` and `compare` (Ubuntu ships 6), then to
# nix. Not named `magick`: `command -v magick` would find the function.
im() {
  if command -v magick >/dev/null 2>&1; then
    magick "$@"
  elif command -v convert >/dev/null 2>&1; then
    if [ "${1:-}" = compare ]; then
      shift
      compare "$@"
    else
      convert "$@"
    fi
  else
    nix shell nixpkgs#imagemagick -c magick "$@"
  fi
}

# stage <src> <dest>: copy a tree into the cache, keeping the dest's build
# output and .dart_tool so rebuilds are incremental.
stage() {
  mkdir -p "$2"
  with_tool rsync rsync rsync -a --delete \
    --exclude=/.git --exclude=.dart_tool --exclude=build \
    "$1/" "$2/"
}

# build_app <app dir>: a Linux release bundle; the log stays beside it as
# build.log.
build_app() {
  (
    cd "$1"
    local root
    root="$(hook_flutter_root)"
    if [ -n "$root" ]; then export FLUTTER_ROOT="$root"; fi
    { flutter pub get --offline || flutter pub get; } >build.log 2>&1
    flutter build linux --release >>build.log 2>&1
  )
}

# link_except <src dir> <dest dir> <names...>: fill dest with symlinks to
# every entry of src except the named ones.
link_except() {
  local src=$1 dest=$2 entry name skip
  shift 2
  mkdir -p "$dest"
  for entry in "$src"/* "$src"/.[!.]*; do
    [ -e "$entry" ] || [ -L "$entry" ] || continue
    name="$(basename "$entry")"
    skip=0
    for s in "$@"; do [ "$name" = "$s" ] && skip=1; done
    [ "$skip" = 1 ] || ln -s "$entry" "$dest/$name"
  done
}

# hook_flutter_root: prints a FLUTTER_ROOT to build with, or nothing when the
# SDK on PATH needs none.
#
# Build hooks that compile shaders (liquid_glass_renderer's, through
# flutter_gpu_shaders) find impellerc by walking up from the Dart executable
# they run on to `bin/cache/`. Nix links the SDK's dart-sdk to a separate
# store path, so that walk finds no cache, and flutter_tools hands hooks no
# IMPELLERC. Rebuild the SDK as a tree of links whose dart-sdk/bin/dart and
# dartvm are real copies, so the walk lands back in the SDK. A regular
# Flutter install skips all of this.
hook_flutter_root() {
  local sdk real shim
  sdk="$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")"
  [ -e "$sdk/bin/cache/dart-sdk/bin/dart" ] || return 0
  real="$(readlink -f "$sdk/bin/cache/dart-sdk/bin/dart")"
  case $real in */bin/cache/dart-sdk/bin/dart) return 0 ;; esac
  shim="${XDG_CACHE_HOME:-$HOME/.cache}/liquid_glass_lens/flutter-root-$(basename "$sdk")"
  if [ ! -x "$shim/bin/cache/dart-sdk/bin/dartvm" ]; then
    rm -rf "$shim" "$shim.tmp"
    link_except "$sdk" "$shim.tmp" bin
    link_except "$sdk/bin" "$shim.tmp/bin" cache
    link_except "$sdk/bin/cache" "$shim.tmp/bin/cache" dart-sdk
    link_except "$sdk/bin/cache/dart-sdk/" "$shim.tmp/bin/cache/dart-sdk" bin
    link_except "$sdk/bin/cache/dart-sdk/bin/" "$shim.tmp/bin/cache/dart-sdk/bin" dart dartvm
    cp -L "$sdk/bin/cache/dart-sdk/bin/dart" "$sdk/bin/cache/dart-sdk/bin/dartvm" \
      "$shim.tmp/bin/cache/dart-sdk/bin/"
    mv "$shim.tmp" "$shim"
  fi
  echo "$shim"
}

# build <staged tree>: a release bundle of the lab.
build() { build_app "$1/tool/lab"; }

# NixOS: the bundle links libwayland-client through GTK, which the loader
# cannot find on its own. Resolve it once through nix when it is missing.
extra_ld=""
wayland_libs() {
  local bin=$1 linked
  [ -z "$extra_ld" ] && command -v ldd >/dev/null 2>&1 || return 0
  linked="$(ldd "$bin" 2>/dev/null || true)"
  case $linked in
    *"libwayland-client"*"not found"*)
      if ! extra_ld="$(nix build --no-link --print-out-paths 'nixpkgs#wayland^out')"; then
        echo "error: nix could not provide libwayland-client for the bundle" >&2
        exit 1
      fi
      extra_ld="$extra_ld/lib"
      ;;
  esac
}

# render_bin <binary> <png> [VAR=value...]: run a bundle that writes a PNG to
# $LAB_SNAPSHOT under Xvfb at a 2x device pixel ratio, with the extra
# variables in its environment. Exits when no PNG appears, and, with
# render_require_lens=1, when the bundle's log does not report both
# `shaderFilters=true` and `lensShader=true` (the lab and the comparison app
# print them at start).
render_bin() {
  local bin=$1 png=$2
  shift 2
  wayland_libs "$bin"
  local ld_path="${LD_LIBRARY_PATH:-}"
  if [ -n "$extra_ld" ]; then ld_path="$extra_ld${ld_path:+:$ld_path}"; fi
  rm -f "$png"
  with_tool xvfb-run xvfb-run xvfb-run -a -s "-screen 0 2560x1800x24" \
    env GDK_SCALE=2 "LD_LIBRARY_PATH=$ld_path" LAB_SNAPSHOT="$png" "$@" \
    timeout 120 "$bin" >"$png.log" 2>&1 || true
  if [ ! -s "$png" ]; then
    echo "error: $(basename "$bin") wrote no snapshot ($*); see $png.log" >&2
    exit 1
  fi
  if [ "${render_require_lens:-0}" = 1 ] && {
    ! grep -q 'shaderFilters=true' "$png.log" ||
      ! grep -q 'lensShader=true' "$png.log"
  }; then
    echo "error: $(basename "$bin") rendered without the lens shader ($*):" >&2
    grep -E 'shaderFilters=|lensShader=' "$png.log" >&2 || echo "  (no shader line in the log)" >&2
    echo "  a frosted fallback must not ship captioned as the lens; see $png.log" >&2
    exit 1
  fi
  rm -f "$png.log"
}

# render <staged tree> <scene> <png> [VAR=value...]: one lab scene.
render() {
  local tree=$1 scene=$2 png=$3
  shift 3
  render_bin "$tree/tool/lab/build/linux/x64/release/bundle/liquid_glass_lab" \
    "$png" LAB_SCENE="$scene" "$@"
}

label() { # label <in> <out> <text>
  im "$1" -gravity north -background '#222' -fill white -pointsize 34 \
    -splice 0x60 -annotate +0+12 "$3" "$2"
}

# changed_pixels <a.png> <b.png> [<diff.png>]: the count of pixels differing
# by more than 1% fuzz, or a non-numeric message when compare fails.
changed_pixels() {
  local out
  out=$(im compare -metric AE -fuzz 1% "$1" "$2" "${3:-null:}" 2>&1 >/dev/null || true)
  echo "${out%% *}"
}
