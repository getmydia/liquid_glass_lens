# liquid_glass_lens

![A large glass panel and a round lens bending bright diagonal bands and a giant invented word, with glass buttons, chips and a slider below](doc/images/hero.png)

A Flutter package for refracting glass surfaces and the controls that sit on them. On Impeller, a fragment shader bends the blurred backdrop around the rim and adds a specular highlight. Where shader backdrop filters are unavailable (Skia, the web, and `flutter test`), surfaces keep a frosted look. Video player chrome over a native video surface skips the backdrop sample and paints dry glass directly.

The kit includes buttons, icon buttons, chips, badges, sliders, dialogs, sheets, and popovers. Tint strength rises with the brightness of what is behind the surface, and the Liquid Glass branch responds to Reduce Transparency and Increase Contrast (read from the OS on iOS and macOS, or passed through `GlassAccessibilityScope` elsewhere).

## Screenshots

These were rendered headless on Linux under Impeller (OpenGL) using [`tool/screenshots.sh`](tool/screenshots.sh) against the scenes in [`tool/lab`](tool/lab). All text and artwork are invented.

| | Dark | Light |
| --- | --- | --- |
| Kit: every control, `liquid: true` (left) and `liquid: false` (right) | ![Kit, dark](doc/images/kit-dark.png) | ![Kit, light](doc/images/kit-light.png) |
| Artwork: controls over a busy backdrop | ![Artwork, dark](doc/images/artwork-dark.png) | ![Artwork, light](doc/images/artwork-light.png) |
| Panel: a sidebar and a dialog pane | ![Panel, dark](doc/images/panel-dark.png) | ![Panel, light](doc/images/panel-light.png) |
| Grid: lens, panel and clear glass on a test pattern | ![Grid, dark](doc/images/grid-dark.png) | ![Grid, light](doc/images/grid-light.png) |
| OSD: player chrome over video | ![OSD](doc/images/osd-dark.png) | (dark only) |

The light kit uses a light `GlassTheme` with dark `foreground` and `onGlass` colours and a dark `prominentFill` paired with a white `background`. The OSD scene is video chrome and ignores the theme. Its four quadrants show a bright frame and a dark frame, with live backdrop sampling on the left and dry glass on the right.

### Accessibility

Below is the Liquid Glass half of the kit under each accessibility flag, driven through `GlassAccessibilityScope`.

![The kit three times: default, Reduce Transparency with opaque fills, Increase Contrast with stronger tints and rims](doc/images/accessibility.png)

Reduce Transparency replaces the glass with an opaque fill. Increase Contrast raises the tint and draws a visible rim. Both work on the Liquid Glass branch. When `liquid: false`, the kit's controls fall back to plain Material widgets and ignore both flags (see [`doc/comparison.md`](doc/comparison.md#liquid_glass_lens) for the exact breakdown).

## Comparison

![The same glass buttons drawn by six approaches over one backdrop](doc/images/compare-sheet.png)

Every tile above draws the same controls, a Play and a Shuffle button over three icon buttons, at the same size over the same backdrop. They are rendered by [`tool/compare`](tool/compare/lib/main.dart) with each library's own button widgets at their documented defaults. The top-left tile is a standard Flutter `BackdropFilter` blur in the same shapes, for reference. This package's tile uses `GlassButton` and `GlassIconButton`, set to the 48 px the other libraries default to (their own default is SwiftUI's smaller size). Like Apple's glass controls they blur lightly, so the backdrop shows through softened, and the lens bends it at the rim. `liquid_glass_renderer` and `glassmorphism` ship no buttons, so theirs are each library's glass shape at button size holding the same icon and label. `liquid_glass_renderer` needs Flutter GPU for refraction, which Linux does not support, so its tile shows that package's `FakeGlass` fallback.

![A Flutter BackdropFilter blur beside this package's lens over diagonal stripes, each with a 3x zoom of its top-left corner; the stripes bend around the lens rim and run straight under the blur](doc/images/compare-showcase.png)

At a lighter blur the lens effect is easier to see. Both panels above use blur sigma 4 and the same tint, with a 3x zoom on the top-left corner. Left is a Flutter `BackdropFilter`; right is `LiquidGlassFilter` with the lens profile, where the diagonal stripes curve around the rim and pick up a specular highlight.

### Next to native iOS

![The kit's Liquid Glass controls on the left and SwiftUI's glass controls on an iPhone on the right, over the same backdrop](doc/images/compare-controls.png)

The controls are what an app shows most, so here is the kit beside Apple's own. The right column is SwiftUI on an iPhone 15 Pro Max running iOS 27.2, captured by [`tool/compare_native`](tool/compare_native) over the kit scene's backdrop. The left column is the kit drawn at the app's positions, so both columns have the same width and layout. The buttons and slider are SwiftUI's own (`.glass`, `.glassProminent`, `Slider`) at their defaults. SwiftUI has no chip or badge and only shows menus and alerts as system presentations, so those are text in a `glassEffect` shape. The phone has no room for the menu and dialog side by side, so on both sides they are stacked over the same stripes. It is a reference for what the platform draws, not a Flutter library, and it has no column in the table below.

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

Every cell links to file-and-line evidence at the pinned version in [`doc/comparison.md`](doc/comparison.md).

`liquid_glass_renderer` renders refracting glass shapes that blend into each other via Flutter GPU on Impeller, with a `FakeGlass` fallback elsewhere. The other three are built on `BackdropFilter`. `flutter_liquid_glass` pairs a blur and painted highlights for containers, buttons, cards, and a navigation bar. `liquid_glass_kit` ships a themeable widget set with an app-wide quality setting, and `glassmorphism` offers containers configured per widget with a gradient fill and gradient border.

## Install

```sh
flutter pub add liquid_glass_lens material_ui
```

This package requires Flutter 3.50 or later. Add [`material_ui`](https://pub.dev/packages/material_ui) as a direct dependency as well, since `liquid_glass_lens` builds on it and the quick start imports it.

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

Import both `package:liquid_glass_lens/liquid_glass_lens.dart` and `package:material_ui/material_ui.dart`. A fuller app lives in [`example/lib/main.dart`](example/lib/main.dart).

Set `GlassStyle(liquid: true)` to enable the lens, or `false` to stay on the frosted look everywhere. `GlassAccessibilityHost` supplies Reduce Transparency and Increase Contrast to descendant glass widgets. It reads system values on iOS and macOS. On other platforms it reports both as off, and you can pass overrides with `GlassAccessibilityScope`.

## Theming

`GlassTheme` is a `ThemeExtension` whose fields are all optional and default to a warm dark palette. The package bundles no font, so button labels inherit your app's text font unless you pass `fontFamily`.

```dart
ThemeData(
  brightness: Brightness.dark,
  extensions: const [
    GlassStyle(liquid: true),
    GlassTheme(
      foreground: Color(0xFFF4F4F6),
      accent: Color(0xFF5AB0FF), // prominent buttons, slider tracks
      surface: Color(0xFF1A1C22),
      controlRadius: 14,
      modalRadius: 24,
      // For a light theme: dark glass labels, dark selected fills.
      // onGlass: Color(0xFF17171C),
      // prominentFill: Color(0xFF17171C),
      // background: Color(0xFFFFFFFF), // the label on prominentFill
      // onAccent: Color(0xFFFFFFFF), // the label on accent, when the
      //                              // default pick needs overriding
    ),
  ],
)
```

If you need custom glass roles such as toolbars or side panes, build on `GlassSurface`. The kit's own presets are `GlassSurface.control` and `GlassSurface.faux`.

## Performance

Every live lens surface costs two backdrop passes (a blur followed by the lens shader on that blurred output). Keep the count of visible live surfaces low. In long scrolling lists of cards, use `GlassSurface.faux` to paint the glass look with zero backdrop passes. On the frosted fallback, surfaces inside a `BackdropGroup` with `grouped: true` share a single backdrop pass, though the lens never joins a group (see [`doc/liquid-glass.md`](doc/liquid-glass.md#two-backdrop-passes) for why).

## Known limits

- Flutter web lacks shader filters, leaving it on the frosted fallback, and a web `HtmlElementView` (such as a `<video>` element) cannot be blurred.
- Player chrome glass (the OSD) is enabled on iOS and macOS only. When the lens shader runs on Impeller over a Flutter texture video, it samples the video; over a native video surface, it drops to dry glass.
- Reduce Transparency and Increase Contrast apply to the Liquid Glass branch only. Under `liquid: false`, the kit's controls are plain Material widgets and follow neither setting. System values are read on iOS and macOS only; elsewhere set them through `GlassAccessibilityScope`.
- Frosted controls pull their colours from your Material theme (buttons, chips, `canvasColor`) and ignore `GlassTheme`.
- The legibility test covers dark tints only.
- Visual pixel diffs run on Linux under Xvfb (`tool/glass-diff.sh`), because `flutter test` cannot render the lens.

## How it works

[`doc/liquid-glass.md`](doc/liquid-glass.md) goes through where glass is used, the shader, the OSD, tint and legibility, the lab, and the visual diff. [`doc/screenshots.md`](doc/screenshots.md) explains how the screenshots above are generated.

## Origin

Extracted from [Mydia](https://github.com/getmydia/mydia), a self-hosted media manager.

## License

MIT. See [LICENSE](LICENSE).
