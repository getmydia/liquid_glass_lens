# liquid_glass_lens

![A large glass panel and a round lens bending bright diagonal bands and a giant invented word, with glass buttons, chips and a slider below](doc/images/hero.png)

Liquid Glass for Flutter. A fragment shader bends, frosts and lights the
backdrop behind each glass surface, and a set of controls (buttons, chips,
badges, sliders, dialogs, sheets and popovers) is built on those surfaces.
Where the shader cannot run (Skia, the web, `flutter test`) every surface
keeps a frosted look, and player chrome over native video paints glass with
no backdrop sample at all. The tint rises with the brightness of what is
behind it, and the Liquid Glass branch follows Reduce Transparency and
Increase Contrast (system values on iOS and macOS; elsewhere set them through
`GlassAccessibilityScope`).

## Screenshots

Rendered headless on Linux (Impeller, OpenGL) by
[`tool/screenshots.sh`](tool/screenshots.sh) from the scenes in
[`tool/lab`](tool/lab). All text and artwork is invented.

| | Dark | Light |
| --- | --- | --- |
| Kit: every control, `liquid: true` (left) and `liquid: false` (right) | ![Kit, dark](doc/images/kit-dark.png) | ![Kit, light](doc/images/kit-light.png) |
| Artwork: controls over a busy backdrop | ![Artwork, dark](doc/images/artwork-dark.png) | ![Artwork, light](doc/images/artwork-light.png) |
| Panel: a sidebar and a dialog pane | ![Panel, dark](doc/images/panel-dark.png) | ![Panel, light](doc/images/panel-light.png) |
| Grid: lens, panel and clear glass on a test pattern | ![Grid, dark](doc/images/grid-dark.png) | ![Grid, light](doc/images/grid-light.png) |
| OSD: player chrome over video | ![OSD](doc/images/osd-dark.png) | (dark only) |

The light kit runs under a light `GlassTheme` (dark `foreground` and
`onGlass`, a dark `prominentFill` under a white `background`). The OSD is
video chrome and ignores the theme; its four quadrants are a bright and a dark
frame, each with the glass sampling the video (left) and with dry glass
(right).

### Accessibility

The Liquid Glass half of the kit with each setting on, set through
`GlassAccessibilityScope`.

![The kit three times: default, Reduce Transparency with opaque fills, Increase Contrast with stronger tints and rims](doc/images/accessibility.png)

Reduce Transparency swaps the glass for an opaque fill. Increase Contrast
raises the tint and draws a visible rim. Both apply on the Liquid Glass
branch; with `liquid: false` the kit's controls are plain Material and follow
neither (details in [`doc/comparison.md`](doc/comparison.md#liquid_glass_lens)).

## Compared with other Flutter glass libraries

![The same glass panel drawn by six approaches over one backdrop](doc/images/compare-sheet.png)

One 320x200 panel over the same backdrop, drawn through each library's main
glass widget at its documented defaults
([`tool/compare`](tool/compare/lib/main.dart)). The top left panel is a plain
Flutter `BackdropFilter` blur for reference. This package's panel is
`GlassSurface.control`, the kit's control role: a heavy blur first, so its
lens bends an already soft backdrop and reads close to a blur at this size.
`liquid_glass_renderer` refracts only with Flutter GPU, which Linux lacks, so
its panel shows the library's own `FakeGlass` fallback, as its caption says.

![A Flutter BackdropFilter blur beside this package's lens over diagonal stripes, each with a 3x zoom of its top-left corner; the stripes bend around the lens rim and run straight under the blur](doc/images/compare-showcase.png)

What the lens adds, at a light blur: a `BackdropFilter` (left) and
`LiquidGlassFilter` with the lens profile (right), both at blur sigma 4
under the same tint, with a 3x zoom of the top-left corner. Under the lens the
stripes bend around the rim and the edge catches a specular highlight.

| Feature | liquid_glass_lens | [liquid_glass_renderer](https://pub.dev/packages/liquid_glass_renderer) | [flutter_liquid_glass](https://pub.dev/packages/flutter_liquid_glass) | [liquid_glass_kit](https://pub.dev/packages/liquid_glass_kit) | [glassmorphism](https://pub.dev/packages/glassmorphism) |
| --- | --- | --- | --- | --- | --- |
| Refraction lens | [yes](doc/comparison.md#liquid_glass_lens) | [yes](doc/comparison.md#liquid_glass_renderer) | [no](doc/comparison.md#flutter_liquid_glass) | [no](doc/comparison.md#liquid_glass_kit) | [no](doc/comparison.md#glassmorphism) |
| Dry fallback (no backdrop sample) | [yes](doc/comparison.md#liquid_glass_lens) | [no](doc/comparison.md#liquid_glass_renderer) | [partial](doc/comparison.md#flutter_liquid_glass) | [partial](doc/comparison.md#liquid_glass_kit) | [partial](doc/comparison.md#glassmorphism) |
| Reduce Transparency / Increase Contrast | [partial](doc/comparison.md#liquid_glass_lens) | [no](doc/comparison.md#liquid_glass_renderer) | [no](doc/comparison.md#flutter_liquid_glass) | [no](doc/comparison.md#liquid_glass_kit) | [no](doc/comparison.md#glassmorphism) |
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
flutter pub add liquid_glass_lens material_ui
```

The package needs Flutter 3.50 or later and builds on
[`material_ui`](https://pub.dev/packages/material_ui), which the quick start
below imports, so add it as a direct dependency too.

## Quick start

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassSupport.initialize(); // loads the lens shader, once
  runApp(MaterialApp(
    theme: ThemeData(brightness: Brightness.dark, extensions: const [GlassTheme(), GlassStyle(liquid: true)]),
    builder: (context, child) => GlassAccessibilityHost(child: child!),
    home: Container(alignment: Alignment.center, // glass needs a backdrop to bend
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF1B2A49), Color(0xFF8E4585), Color(0xFFE9A23B)])),
      child: GlassButton(label: 'Press me', onPressed: () {})),
  ));
}
```

Imports: `package:liquid_glass_lens/liquid_glass_lens.dart` and
`package:material_ui/material_ui.dart`. A fuller version is in
[`example/lib/main.dart`](example/lib/main.dart).

`GlassStyle(liquid: true)` turns the lens on; `false` keeps the frosted look
everywhere. `GlassAccessibilityHost` feeds Reduce Transparency and Increase
Contrast to the glass below it: the system values on iOS and macOS; on other
platforms it reports neither, so set them through `GlassAccessibilityScope`.

## Theming

`GlassTheme` is a `ThemeExtension`. Every field is optional and falls back to
a warm dark palette. The package ships no font: unless you set `fontFamily`,
glass button labels use your app's text font.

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
      // For a light theme: dark glass labels, dark selected fills.
      // onGlass: Color(0xFF17171C),
      // prominentFill: Color(0xFF17171C),
      // background: Color(0xFFFFFFFF), // the label on prominentFill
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
- Reduce Transparency and Increase Contrast reach the Liquid Glass branch
  only; with `liquid: false` the kit's controls are plain Material and follow
  neither. The system values come from iOS and macOS; on other platforms set
  them through `GlassAccessibilityScope`.
- The kit's frosted controls take their colours from your Material theme
  (buttons, chips, `canvasColor`), not from `GlassTheme`.
- The legibility test covers dark tints only.
- Pixels are checked on Linux under Xvfb (`tool/glass-diff.sh`); `flutter
  test` cannot render the lens.

## How it works

[`doc/liquid-glass.md`](doc/liquid-glass.md) covers where glass goes, the
shader, the OSD, tint and legibility, the lab and the visual diff.
[`doc/screenshots.md`](doc/screenshots.md) covers how the images above are
made.

## Origin

Extracted from [Mydia](https://github.com/getmydia/mydia), a self-hosted media manager.

## License

MIT. See [LICENSE](LICENSE).
