# README images

The README images live in this repository under `doc/images/`, linked by
relative path, so they render on GitHub, on pub.dev (which resolves them
against the repository) and in a local checkout. They also ship in the
package archive, compressed losslessly.

`tool/screenshots.sh` renders them headless on Linux (Impeller, OpenGL ES,
Xvfb) from the lab ([`tool/lab`](../tool/lab)) and the comparison app
([`tool/compare`](../tool/compare/lib/main.dart)):

```sh
tool/screenshots.sh           # write doc/images/*.png
tool/screenshots.sh --check   # exit 1 when doc/images/ is stale
```

Lab renders run with `LAB_CLEAN=1`, which hides the lab's own sample tags and
shader toggle; `tool/glass-diff.sh` leaves it unset so its renders still match
their baselines. Every lab and comparison render must log
`shaderFilters=true` and `lensShader=true`, or the script stops: a frosted
fallback never ships captioned as the lens.

## A pinned render environment

`--check` compares pixels, so a render has to come out the same on every
machine. Both `tool/screenshots.sh` and `tool/glass-diff.sh` therefore re-run
themselves inside the `render` shell of [`flake.nix`](../flake.nix)
(`nix develop .#render`), locally and in CI alike. It pins, to one nixpkgs
revision (locked in `flake.lock`):

- Flutter, GTK, Xvfb and ImageMagick;
- Mesa, forced to llvmpipe through the GL vendor variables, so the host's
  graphics drivers never load;
- the fonts: Inter, Outfit and DejaVu through `FONTCONFIG_FILE`, and no
  host or user font directory.

Each bundle also starts from an empty environment
([`tool/render-lib.sh`](../tool/render-lib.sh), `render_bin`): no session
D-Bus (the desktop portal would hand Flutter the host's display and text
scaling, and does so unreliably), in-memory GSettings, a private `HOME`, a
device pixel ratio of 2 and no Mesa shader cache. Crops in the script are in
logical pixels and scaled to the render.

All this needs nix on x86_64 Linux. Without nix, `LGL_RENDER_ENV=host`
renders with host tools (`flutter` on `PATH`; ImageMagick, `xvfb-run` and
`rsync` installed), but the images will not match `doc/images/`, so `--check`
means nothing there.

## The native reference

[`tool/compare_native`](../tool/compare_native) is a small SwiftUI app that
draws the comparison scenes with Apple's own glass (`glassEffect`), as a
reference beside the Flutter libraries. The window server composites that
glass, so it cannot be rendered headless or on Linux: it is captured on a Mac
and the captures are committed.

```sh
tool/compare_native/capture.sh   # on macOS 26 or later, with Xcode
```

The app draws over the two backdrops tool/compare renders,
`tool/compare_native/Resources/backdrop.png` and `stripes.png`, which
`tool/screenshots.sh` writes and `--check` compares like any image. It puts a
borderless, shadowless window on screen and captures that window with
ScreenCaptureKit at the display's scale (2x on a Retina display, like the
Linux renders), into `tool/compare_native/captures/panel.png` and
`showcase.png`. No pixel is edited afterwards.

`tool/screenshots.sh` treats the captures as inputs: it never re-renders
them, it only shows each one through tool/compare under the same caption bar
as the other panels, as `doc/images/compare-swiftui.png`, a panel of
`compare-sheet.png` and a column of `compare-showcase.png`. Because the input
PNGs are committed, `--check` on Linux stays deterministic. Without captures
the native panel and column are left out. After a new capture, run
`tool/screenshots.sh` on Linux and commit the captures and the images
together.

The capture needs Screen Recording permission for the app. The first run
asks for it, which lists `CompareNative` under System Settings > Privacy &
Security > Screen Recording, and stops; allow it there and run the script
again. An ad-hoc signature changes whenever the app's code does, and macOS
then asks again; `CODESIGN_IDENTITY=<identity>` signs with a stable identity
instead. The display has to be awake and unlocked.

All text and artwork in the images is invented.
