# liquid_glass_lens

![A glass control panel over a gradient backdrop with invented text](doc/images/artwork-dark.png)

Liquid Glass for Flutter. A fragment shader bends, frosts and lights the
backdrop behind each glass surface, and a set of controls (buttons, chips,
badges, sliders, dialogs, sheets and popovers) is built on those surfaces.
Where the shader cannot run (Skia, the web, `flutter test`) every surface
keeps a frosted look, and player chrome over native video paints glass with
no backdrop sample at all. Reduce Transparency and Increase Contrast are
honoured, and the tint rises with the brightness of what is behind it.

## Screenshots

Rendered headless on Linux (Impeller, OpenGL) by
[`tool/screenshots.sh`](tool/screenshots.sh) from the scenes in
[`tool/lab`](tool/lab). All text and artwork is invented.

| | Dark | Light |
| --- | --- | --- |
| Grid: the lens rim on a test pattern | ![Grid, dark](doc/images/grid-dark.png) | ![Grid, light](doc/images/grid-light.png) |
| Artwork: a control over a busy backdrop | ![Artwork, dark](doc/images/artwork-dark.png) | ![Artwork, light](doc/images/artwork-light.png) |
| Panel: a large tinted pane | ![Panel, dark](doc/images/panel-dark.png) | ![Panel, light](doc/images/panel-light.png) |
| OSD: player chrome over video | ![OSD](doc/images/osd-dark.png) | (dark only) |
| Kit: the controls | ![Kit](doc/images/kit-dark.png) | (dark only) |

The OSD is video chrome and ignores the theme. The kit is dark only for now:
see [Known limits](#known-limits).

### Accessibility

The same kit scene with each system setting on.

| Reduce Transparency | Increase Contrast |
| --- | --- |
| ![Kit with Reduce Transparency](doc/images/kit-dark-reduceTransparency.png) | ![Kit with Increase Contrast](doc/images/kit-dark-increaseContrast.png) |

Reduce Transparency swaps the glass for an opaque fill. Increase Contrast
raises the tint and draws a visible rim.

## Compared with other Flutter glass libraries

![The same glass panel drawn by six approaches over one backdrop](doc/images/compare-sheet.png)

One 320x200 panel over the same backdrop, drawn through each library's main
glass widget at its documented defaults
([`tool/compare`](tool/compare/lib/main.dart)). The top left panel is a plain
Flutter `BackdropFilter` blur for reference. `liquid_glass_renderer` refracts
only with Flutter GPU, which Linux lacks, so its panel shows the library's
own `FakeGlass` fallback, as its caption says.

| Feature | liquid_glass_lens | [liquid_glass_renderer](https://pub.dev/packages/liquid_glass_renderer) | [flutter_liquid_glass](https://pub.dev/packages/flutter_liquid_glass) | [liquid_glass_kit](https://pub.dev/packages/liquid_glass_kit) | [glassmorphism](https://pub.dev/packages/glassmorphism) |
| --- | --- | --- | --- | --- | --- |
| Refraction lens | [yes](doc/comparison.md#liquid_glass_lens) | [yes](doc/comparison.md#liquid_glass_renderer) | [no](doc/comparison.md#flutter_liquid_glass) | [no](doc/comparison.md#liquid_glass_kit) | [no](doc/comparison.md#glassmorphism) |
| Dry fallback (no backdrop sample) | [yes](doc/comparison.md#liquid_glass_lens) | [no](doc/comparison.md#liquid_glass_renderer) | [partial](doc/comparison.md#flutter_liquid_glass) | [partial](doc/comparison.md#liquid_glass_kit) | [partial](doc/comparison.md#glassmorphism) |
| Reduce Transparency / Increase Contrast | [yes](doc/comparison.md#liquid_glass_lens) | [no](doc/comparison.md#liquid_glass_renderer) | [no](doc/comparison.md#flutter_liquid_glass) | [no](doc/comparison.md#liquid_glass_kit) | [no](doc/comparison.md#glassmorphism) |
| Adaptive tint, tested legibility floor | [yes](doc/comparison.md#liquid_glass_lens) | [partial](doc/comparison.md#liquid_glass_renderer) | [no](doc/comparison.md#flutter_liquid_glass) | [no](doc/comparison.md#liquid_glass_kit) | [no](doc/comparison.md#glassmorphism) |
| Impeller and Skia | [partial](doc/comparison.md#liquid_glass_lens) | [partial](doc/comparison.md#liquid_glass_renderer) | [yes](doc/comparison.md#flutter_liquid_glass) | [yes](doc/comparison.md#liquid_glass_kit) | [yes](doc/comparison.md#glassmorphism) |
| Web | [partial](doc/comparison.md#liquid_glass_lens) | [partial](doc/comparison.md#liquid_glass_renderer) | [yes](doc/comparison.md#flutter_liquid_glass) | [yes](doc/comparison.md#liquid_glass_kit) | [yes](doc/comparison.md#glassmorphism) |
| Control kit | [yes](doc/comparison.md#liquid_glass_lens) | [partial](doc/comparison.md#liquid_glass_renderer) | [yes](doc/comparison.md#flutter_liquid_glass) | [yes](doc/comparison.md#liquid_glass_kit) | [no](doc/comparison.md#glassmorphism) |
| Tested platforms | [partial](doc/comparison.md#liquid_glass_lens) | [yes](doc/comparison.md#liquid_glass_renderer) | [no](doc/comparison.md#flutter_liquid_glass) | [partial](doc/comparison.md#liquid_glass_kit) | [partial](doc/comparison.md#glassmorphism) |

Each cell links to its evidence, file and line at the pinned version, in
[`doc/comparison.md`](doc/comparison.md).

- **liquid_glass_renderer** renders refracting glass shapes that blend into
  each other, through Flutter GPU on Impeller, with a `FakeGlass` fallback
  elsewhere.
- **flutter_liquid_glass** offers glass containers, buttons, cards and a
  navigation bar built on a `BackdropFilter` blur with painted highlights.
- **liquid_glass_kit** offers a themeable set of glass widgets built on a
  `BackdropFilter` blur, with an app-wide quality setting.
- **glassmorphism** offers containers with a blurred backdrop, a gradient
  fill and a gradient border, configured per widget.

## Install

```sh
flutter pub add liquid_glass_lens
```

The package needs Flutter 3.50 or later and builds on
[`material_ui`](https://pub.dev/packages/material_ui).

## Quick start

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassSupport.initialize(); // loads the lens shader, once
  runApp(MaterialApp(
    theme: ThemeData(extensions: const [GlassTheme(), GlassStyle(liquid: true)]),
    builder: (context, child) => GlassAccessibilityHost(child: child!),
    home: Center(child: GlassButton(label: 'Press me', onPressed: () {})),
  ));
}
```

Imports: `package:liquid_glass_lens/liquid_glass_lens.dart` and
`package:material_ui/material_ui.dart`. A fuller version is in
[`example/lib/main.dart`](example/lib/main.dart).

`GlassStyle(liquid: true)` turns the lens on; `false` keeps the frosted look
everywhere. `GlassAccessibilityHost` feeds the two system settings to every
glass widget below it.

## Theming

`GlassTheme` is a `ThemeExtension`. Every field is optional and falls back to
a warm dark palette.

```dart
ThemeData(
  brightness: Brightness.dark,
  extensions: const [
    GlassStyle(liquid: true),
    GlassTheme(
      foreground: Color(0xFFF4F4F6),
      accent: Color(0xFF5AB0FF),
      surface: Color(0xFF1A1C22),
      controlRadius: 14,
      modalRadius: 24,
    ),
  ],
)
```

For your own glass roles (toolbars, side panes, overlays) build on
`GlassSurface`; `GlassSurface.control` and `GlassSurface.faux` are the kit's
own treatments.

## Performance

Each glass surface with the lens costs two backdrop passes: a blur, then the
lens shader on the blurred result. Keep the number of visible live surfaces
small. For long lists of cards, `GlassSurface.faux` draws the glass with no
backdrop pass at all. Under the frosted fallback, surfaces inside a
`BackdropGroup` with `grouped: true` share one backdrop pass; the lens itself
never joins the group (the reasons are in
[`doc/liquid-glass.md`](doc/liquid-glass.md#two-backdrop-passes)).

## Known limits

- The web has no shader filters, so it gets the frosted look, and a web
  `HtmlElementView` (a `<video>` element, for one) cannot be blurred.
- Glass on player chrome (the OSD) is on only on iOS and macOS. It samples
  the video when the lens shader runs on Impeller and the video is a Flutter
  texture, and falls back to dry glass over a native video surface.
- The kit is dark first. `GlassButton`'s liquid label and the frosted
  `GlassDialog` secondary action draw white whatever the theme says, so a
  light theme leaves them illegible.
- The legibility test covers dark tints only.
- Pixels are checked on Linux under Xvfb (`tool/glass-diff.sh`); `flutter
  test` cannot render the lens.

## How it works

[`doc/liquid-glass.md`](doc/liquid-glass.md) covers where glass goes, the
shader, the OSD, tint and legibility, the lab and the visual diff.

The README images live in this repository under `doc/images/`, linked by
relative path, so they render on GitHub, on pub.dev (which resolves them
against the repository) and in a local checkout. They also ship in the
package archive, compressed losslessly. Regenerate them with
`tool/screenshots.sh`; `tool/screenshots.sh --check` fails when they are
stale.

## Origin

Extracted from [Mydia](https://github.com/getmydia/mydia), a self-hosted media manager.
