# Comparison with other Flutter glass libraries

This is the evidence behind the feature table in the [README](../README.md).
Every cell was read from the library's own source or docs at the version
pinned in [`tool/compare/pubspec.lock`](../tool/compare/pubspec.lock), and
each links the file and line it rests on. Links to other libraries point at
the tag or commit whose files match the published archive byte for byte
(`liquid_glass_kit` differs only in line endings).

| Library | Version | Source checked |
| --- | --- | --- |
| `liquid_glass_lens` | this repository | this repository |
| `liquid_glass_renderer` | 1.0.0-dev.3 (prereleases only) | [tag `liquid_glass_renderer-v1.0.0-dev.3`](https://github.com/whynotmake-it/flutter_liquid_glass/tree/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer) |
| `flutter_liquid_glass` | 1.0.0+1 | [commit `458b6e8`, "Release version 1.0.0+1"](https://github.com/CanArslanDev/flutter_liquid_glass/tree/458b6e89450cd3d2de49f8b65d465a06243257fe) (the repository has no tags) |
| `liquid_glass_kit` | 1.0.0 | [tag `v1.0.0`](https://github.com/EbramWagdy1/liquid_glass_ui/tree/v1.0.0) |
| `glassmorphism` | 4.0.0 | [commit `2f2dfa8`, "Release 4.0.0"](https://github.com/RitickSaha/glassmorphism/tree/2f2dfa846c5a01b935abccd82518184bb16ea8ea) (no 4.0.0 tag) |

The README also shows the kit next to a native reference: SwiftUI's glass
controls on an iPhone, captured by
[`tool/compare_native`](../tool/compare_native) over the kit scene's
backdrop. It shows what the platform draws and has no column below, since it
is not a Flutter library.
[`screenshots.md`](screenshots.md#the-native-reference) covers how it is
captured.

The rows:

- **Refraction lens**: the glass bends the backdrop at its edge, beyond a
  blur and a tint.
- **Dry fallback**: a glass look that needs no backdrop sample, for content
  the backdrop pass cannot read (native platform views such as a video
  surface).
- **Reduce Transparency / Increase Contrast**: the glass follows those two
  system settings.
- **Adaptive tint, tested legibility floor**: the tint follows the backdrop's
  brightness, and a test holds a contrast ratio for labels on it.
- **Impeller and Skia**: the same effect on both renderers.
- **Web**: renders on Flutter web.
- **Control kit**: ready-made controls built on the glass.
- **Tested platforms**: the platforms the library says it is tested on, and
  the tests it ships.

How each tile in `compare-sheet.png` was drawn is in
[`tool/compare/lib/main.dart`](../tool/compare/lib/main.dart): the same
controls per library (a Play and a Shuffle button over three icon buttons,
48 px tall), through its own button widgets at their documented defaults.
`liquid_glass_renderer` and `glassmorphism` have no buttons, so theirs are
their glass shape at button size holding the same icon and label.
`compare-showcase.png` is drawn by the same app: a 360x220 panel (radius 40)
over diagonal stripes, once as a Flutter `BackdropFilter` blur and once
through `LiquidGlassFilter` with the lens profile at a light blur, both at
sigma 4 under the same tint.

## liquid_glass_lens

| Feature | | Evidence |
| --- | --- | --- |
| Refraction lens | yes | A fragment shader, [`shaders/liquid_glass.frag`](../shaders/liquid_glass.frag), run as a backdrop filter by [`LiquidGlassFilter`](../lib/src/render/liquid_glass_filter.dart#L28). |
| Dry fallback | yes | [`DryLiquidGlass`](../lib/src/render/dry_liquid_glass.dart#L15) paints the glass without a backdrop pass. OSD surfaces pick it on their own over a native video surface on iOS and macOS: [`resolveOsdGlassMode`](../lib/src/surface/osd_glass.dart#L20). |
| Reduce Transparency / Increase Contrast | partial | Mostly on the Liquid Glass branch. Reduce Transparency gives `GlassSurface` an opaque fill, ahead of the shader check, so a surface under the frosted fallback gets it too ([`glass_surface.dart`](../lib/src/surface/glass_surface.dart#L236)), and the slider knob turns opaque ([`glass_slider.dart`](../lib/src/kit/glass_slider.dart#L161)). Increase Contrast exists only where the shader runs (a stronger tint and a visible rim, [`glass_surface.dart`](../lib/src/surface/glass_surface.dart#L320)) and on dry OSD glass ([`glass_surface.dart`](../lib/src/surface/glass_surface.dart#L270)). With `GlassStyle(liquid: false)` the kit's controls are plain Material and follow neither: [`glass_button.dart`](../lib/src/kit/glass_button.dart#L108), [`glass_chip.dart`](../lib/src/kit/glass_chip.dart#L57), [`glass_dialog.dart`](../lib/src/kit/glass_dialog.dart#L166). `GlassAccessibilityHost` reads the system values only on iOS and macOS ([`glass_accessibility.dart`](../lib/src/a11y/glass_accessibility.dart#L110), through [`LiquidGlassLensPlugin.swift`](../ios/liquid_glass_lens/Sources/liquid_glass_lens/LiquidGlassLensPlugin.swift)); elsewhere the app sets them through `GlassAccessibilityScope`. |
| Adaptive tint, tested legibility floor | yes | The tint rises with backdrop luma ([`liquid_glass_adaptive.dart`](../lib/src/core/liquid_glass_adaptive.dart#L9), mirroring the shader). [`liquid_glass_legibility_test.dart`](../test/presentation/widgets/glass/liquid_glass_legibility_test.dart#L135) holds 4.5:1 for text and 3:1 for icons over a white backdrop for every role. The test covers the dark tints the package ships; a light theme's tints are the app's to check. |
| Impeller and Skia | partial | The lens needs shader filters, which only Impeller has. Without them every surface keeps its frosted recipe: [`LiquidGlassSupport.initialize`](../lib/src/core/liquid_glass_support.dart#L56). |
| Web | partial | Web has no shader filters, so it gets the frosted recipe ([`liquid_glass_support.dart`](../lib/src/core/liquid_glass_support.dart#L56)), and OSD glass is off ([`osd_glass.dart`](../lib/src/surface/osd_glass.dart#L28)). A web `HtmlElementView` video cannot be blurred at all. |
| Control kit | yes | Button, icon button, chip, badge, slider, dialog, sheet and popover: [`lib/liquid_glass_lens.dart`](../lib/liquid_glass_lens.dart#L14). |
| Tested platforms | partial | Unit and widget tests under [`test/`](../test/), which cannot see pixels (`flutter test` has no Impeller). Pixels are checked on Linux through the lab ([`tool/glass-diff.sh`](../tool/glass-diff.sh)). No device tests in this repository. |

## liquid_glass_renderer

| Feature | | Evidence |
| --- | --- | --- |
| Refraction lens | yes | A rounded bevel refracts the backdrop ([README "Refraction"](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L284)), with Impeller and Flutter GPU ([README "Requirements"](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L48)). Elsewhere it draws `FakeGlass`, which has no refraction ([README](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L396)). On Linux there is no Flutter GPU, so the comparison panel is `FakeGlass`. |
| Dry fallback | no | `FakeGlass` still samples the backdrop through a `BackdropFilterLayer` ([`fake_glass.dart`](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/lib/src/fake_glass.dart#L429)); for no backdrop sample the README says to draw an opaque surface yourself ([README](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L477)). |
| Reduce Transparency / Increase Contrast | no | A search of `lib/` for `highContrast`, `reduceTransparency` and `accessib` finds only a doc comment saying Apple's materials vary with accessibility settings ([`liquid_glass_settings.dart`](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/lib/src/liquid_glass_settings.dart#L103)). |
| Adaptive tint, tested legibility floor | partial | The iOS 27 colour model maps the tint by backdrop luminance ([README](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L264), [`liquid_glass_color_model.dart`](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/lib/src/liquid_glass_color_model.dart#L83)). No test in `test/` checks a contrast ratio (searched for `contrast` and `legib`). |
| Impeller and Skia | partial | Full glass on Impeller with Flutter GPU, `FakeGlass` on Skia ([README](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L396)). |
| Web | partial | Web builds render `FakeGlass` ([`pubspec.yaml`](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/pubspec.yaml#L22), [README "Limitations"](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L502)). |
| Control kit | partial | Glass shapes, blend groups and interaction pieces (`GlassGlow`, `LiquidStretch`) for building controls ([README](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L152)); no buttons, sliders or dialogs in `lib/` ([`liquid_glass_renderer.dart`](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/lib/liquid_glass_renderer.dart)). |
| Tested platforms | yes | "iOS, Android and macOS are the platforms the renderer is tested on" ([README](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/README.md?plain=1#L53)), with a large widget and capture test suite under [`test/src/`](https://github.com/whynotmake-it/flutter_liquid_glass/tree/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/test/src). The pubspec does not list Linux or Windows ([`pubspec.yaml`](https://github.com/whynotmake-it/flutter_liquid_glass/blob/liquid_glass_renderer-v1.0.0-dev.3/packages/liquid_glass_renderer/pubspec.yaml#L24)). |

## flutter_liquid_glass

| Feature | | Evidence |
| --- | --- | --- |
| Refraction lens | no | The glass is a `BackdropFilter` blur ([`liquid_glass_effect.dart`](https://github.com/CanArslanDev/flutter_liquid_glass/blob/458b6e89450cd3d2de49f8b65d465a06243257fe/lib/src/effects/liquid_glass_effect.dart#L31)). What the config calls refraction paints a blurred white band along the top and left edges; the backdrop is not displaced ([`liquid_glass_painter.dart`](https://github.com/CanArslanDev/flutter_liquid_glass/blob/458b6e89450cd3d2de49f8b65d465a06243257fe/lib/src/painters/liquid_glass_painter.dart#L72)). |
| Dry fallback | partial | `blurAmount: 0` drops the `BackdropFilter` ([`liquid_glass_effect.dart`](https://github.com/CanArslanDev/flutter_liquid_glass/blob/458b6e89450cd3d2de49f8b65d465a06243257fe/lib/src/effects/liquid_glass_effect.dart#L31)); nothing picks it for you. |
| Reduce Transparency / Increase Contrast | no | No `MediaQuery` or accessibility reads anywhere in `lib/` (searched for `MediaQuery`, `highContrast`, `Accessib`). |
| Adaptive tint, tested legibility floor | no | `adaptToContent` (on by default, [`liquid_glass_config.dart`](https://github.com/CanArslanDev/flutter_liquid_glass/blob/458b6e89450cd3d2de49f8b65d465a06243257fe/lib/src/models/liquid_glass_config.dart#L13)) adds a 5% blue wash while hovered and does not read the backdrop ([`liquid_glass_painter.dart`](https://github.com/CanArslanDev/flutter_liquid_glass/blob/458b6e89450cd3d2de49f8b65d465a06243257fe/lib/src/painters/liquid_glass_painter.dart#L43)). |
| Impeller and Skia | yes | `BackdropFilter` blur and canvas painting only ([`liquid_glass_effect.dart`](https://github.com/CanArslanDev/flutter_liquid_glass/blob/458b6e89450cd3d2de49f8b65d465a06243257fe/lib/src/effects/liquid_glass_effect.dart#L26)), which both renderers draw. |
| Web | yes | Pure Dart with no platform restrictions ([`pubspec.yaml`](https://github.com/CanArslanDev/flutter_liquid_glass/blob/458b6e89450cd3d2de49f8b65d465a06243257fe/pubspec.yaml)) on the same widgets. Not stated as tested. |
| Control kit | yes | Button, card and navigation bar ([`liquid_glass.dart`](https://github.com/CanArslanDev/flutter_liquid_glass/blob/458b6e89450cd3d2de49f8b65d465a06243257fe/lib/liquid_glass.dart#L9)). |
| Tested platforms | no | No platforms named in the README, and the release commit has no `test/` directory ([tree](https://github.com/CanArslanDev/flutter_liquid_glass/tree/458b6e89450cd3d2de49f8b65d465a06243257fe)). |

## liquid_glass_kit

| Feature | | Evidence |
| --- | --- | --- |
| Refraction lens | no | A `BackdropFilter` blur under a colour fill ([`liquid_glass_container.dart`](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/lib/src/core/liquid_glass_container.dart#L136)). |
| Dry fallback | partial | `LiquidGlassQuality.low` skips the `BackdropFilter` ([`liquid_glass_container.dart`](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/lib/src/core/liquid_glass_container.dart#L110)). It is an app-wide theme setting meant for slow devices ([README](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/README.md?plain=1#L105)), not chosen per surface. |
| Reduce Transparency / Increase Contrast | no | No `MediaQuery` or accessibility reads anywhere in `lib/` (searched for `MediaQuery`, `highContrast`, `Accessib`). |
| Adaptive tint, tested legibility floor | no | A fixed `baseColor` at `baseOpacity` ([`liquid_glass_container.dart`](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/lib/src/core/liquid_glass_container.dart#L94)); white at 20% without a theme ([`liquid_glass_theme.dart`](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/lib/src/theme/liquid_glass_theme.dart#L56)). |
| Impeller and Skia | yes | `BackdropFilter` and a `BoxDecoration` only ([`liquid_glass_container.dart`](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/lib/src/core/liquid_glass_container.dart#L124)). |
| Web | yes | "Fully compatible using the CanvasKit renderer" ([README](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/README.md?plain=1#L14)). |
| Control kit | yes | Button, icon button, floating action button, card, sheet, navigation bar and icon ([`liquid_glass_kit.dart`](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/lib/liquid_glass_kit.dart), [`liquid_glass_button.dart`](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/lib/src/buttons/liquid_glass_button.dart#L150)). |
| Tested platforms | partial | One widget test file ([`test/liquid_glass_kit_test.dart`](https://github.com/EbramWagdy1/liquid_glass_ui/blob/v1.0.0/test/liquid_glass_kit_test.dart)); no platforms named as tested. |

## glassmorphism

| Feature | | Evidence |
| --- | --- | --- |
| Refraction lens | no | A `BackdropFilter` blur under a gradient fill ([`glassmorphism.dart`](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/lib/glassmorphism.dart#L527)). |
| Dry fallback | partial | `blur: 0` drops the `BackdropFilter` ([`glassmorphism.dart`](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/lib/glassmorphism.dart#L527)); nothing picks it for you. |
| Reduce Transparency / Increase Contrast | no | No `MediaQuery` or accessibility reads in [`lib/glassmorphism.dart`](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/lib/glassmorphism.dart) (searched for `MediaQuery`, `highContrast`, `Accessib`). |
| Adaptive tint, tested legibility floor | no | The fill is the gradient you pass ([`glassmorphism.dart`](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/lib/glassmorphism.dart#L518)). |
| Impeller and Skia | yes | `BackdropFilter` and a `DecoratedBox` only ([`glassmorphism.dart`](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/lib/glassmorphism.dart#L518)). |
| Web | yes | "Supports iOS, Android, web, Windows, macOS and Linux" ([README](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/README.md?plain=1#L11)). |
| Control kit | no | Containers only: `GlassmorphicContainer`, `GlassmorphicFlexContainer`, `GlassmorphicBorder` ([`glassmorphism.dart`](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/lib/glassmorphism.dart#L49)). |
| Tested platforms | partial | Widget tests ([`test/glassmorphism_test.dart`](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/test/glassmorphism_test.dart)) run in CI on Ubuntu against the oldest and latest Flutter ([`ci.yml`](https://github.com/RitickSaha/glassmorphism/blob/2f2dfa846c5a01b935abccd82518184bb16ea8ea/.github/workflows/ci.yml)); the six platforms in the README are a support claim, not a per-platform test. |
