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

The script needs `flutter` on `PATH`; ImageMagick, `xvfb-run` and `rsync`
come through `nix shell` when they are missing (see
[`tool/render-lib.sh`](../tool/render-lib.sh)). All text and artwork in the
images is invented.
