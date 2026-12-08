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

[`tool/compare_native`](../tool/compare_native) is a small iOS app that draws
SwiftUI's own glass controls (the `.glass` and `.glassProminent` button
styles, `Slider`, and `glassEffect` shapes for the chips, badge, menu and
alert, which SwiftUI only shows as system presentations) over the kit
scene's backdrop. The buttons, chips and slider sit at the kit's positions;
the alert and menu are stacked at (24, 280) and (24, 470), since a phone has
no room for them side by side. iOS composites that
glass on the device, so it cannot be rendered headless or on Linux: it is
captured on an iPhone and the capture is committed.

```sh
DEVELOPMENT_TEAM=<team id> tool/compare_native/capture.sh   # on a Mac
tool/compare_native/capture.sh --no-build                   # recapture only
```

It needs Xcode 26 or later with an Apple account signed in, xcodegen, and an
iPhone on iOS 26 or later that is connected, unlocked and in Developer Mode,
at least 430 points wide (a Pro Max or Plus). The build signs for the
device, so it runs where the login keychain is unlocked (a Terminal on the
Mac, not an SSH session); `--no-build` only relaunches the installed app and
copies the file, and works over SSH. The first launch may need the developer
trusted under Settings > General > VPN & Device Management.

The app draws over `tool/compare_native/Resources/kit.png`, the lab's
`kit_backdrop` scene (the kit with no controls), which `tool/screenshots.sh`
writes and `--check` compares like any image. Two seconds after launch it
snapshots its own window at the screen's scale (3x) into its Documents
folder, and `capture.sh` copies that to
`tool/compare_native/captures/kit.png`. No pixel is edited afterwards.

`tool/screenshots.sh` treats the capture as an input: it never re-renders it,
it only crops it to the controls and captions it beside the lab's
`kit_phone` scene, the liquid kit at the app's positions with the dialog and
menu stacked the same way, as `doc/images/compare-controls.png`. Both sides
are the same logical 430x620+0+40 crop, so the dialog and menu sit over the
same stripes on each. Because the input PNG is
committed, `--check` on Linux stays deterministic. Without a capture the
image is left out. After a new capture, run `tool/screenshots.sh` on Linux
and commit the capture and the images together.

All text and artwork in the images is invented.
