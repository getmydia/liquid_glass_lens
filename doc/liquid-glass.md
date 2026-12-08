# Liquid Glass

`liquid_glass_lens` draws a Liquid Glass material with its own shader,
`shaders/liquid_glass.frag`, and a kit of glass surfaces and controls on top
of it. The design language is switched per app by `GlassStyle(liquid: true)`
on the theme; the shader is an extra that only runs where Impeller supports
shader filters. Without it, the same widgets paint a frosted recipe.

The package began in the Mydia player; this document is where its design
notes now live.

With the style on, the floating control layer uses the shader. Its numbers
come from `LiquidGlassProfile` (see "Kit mapping"): the shader blurs and
saturates the backdrop, bends it in an edge band that scales with the corner
radius, tints it adaptively (nearly clear over dark content, stronger over
bright content), adds a soft glow along the edges that fades inward (no drawn
outline; on controls it is lit along a diagonal, on panels at the top and
bottom) and volume shading inside, and blooms a press glow under the
pointer. Glass casts the profile's drop shadow for depth. It is tuned to the
iOS 27 look against a capture of SwiftUI's own glass controls on an iPhone
(`tool/compare_native`, shown in `doc/images/compare-controls.png`). With the style off, apps keep their own Material controls and
the kit's frosted `GlassSurface` recipes. An OSD surface takes glass only on
iOS and macOS; see "OSD".

| Piece | File |
| --- | --- |
| Shader | `shaders/liquid_glass.frag` |
| Tokens | `GlassTokens` in `lib/src/theme/glass_tokens.dart` |
| Theme (colours, sizes, hooks) | `lib/src/theme/glass_theme.dart` |
| Shader loader | `lib/src/core/liquid_glass_support.dart` |
| Design-language flag | `lib/src/core/glass_style.dart` |
| Profiles | `lib/src/core/liquid_glass_profile.dart` |
| Uniforms | `lib/src/core/liquid_glass_uniforms.dart` |
| Adaptive tint maths | `lib/src/core/liquid_glass_adaptive.dart` |
| Render object | `lib/src/render/liquid_glass_filter.dart` |
| OSD mode and gate | `lib/src/surface/osd_glass.dart` |
| Dry glass (no backdrop) | `lib/src/render/dry_liquid_glass.dart` |
| Press and hover | `lib/src/render/glass_interaction.dart`, `glass_pointer.dart` |
| Accessibility flags | `lib/src/a11y/`, `ios/` and `macos/` plugin |
| Lab and visual diff | `tool/lab/`, `tool/glass-diff.sh` |

## Where glass goes

Glass belongs to the control layer that floats over content: toolbars and
title bars, floating buttons over hero imagery, sheets, dialogs and popovers,
primary action capsules, badges over artwork, and the capsule behind a
selected segment. Content stays solid: settings rows, inline buttons,
switches, and anything repeated per item in a scrolling list. A slider's track
stays solid; `GlassSlider`'s knob is a solid white capsule, as Apple's is,
and turns into a clear glass lens only while dragged. A video overlay's scrubber and volume slider should keep a
Material white thumb: a clear knob over a white active track refracts white
into white, and at full volume it vanishes. Per-card overlays and metadata
chips stay solid because they repeat in scrolling lists and each glass surface
costs two backdrop passes. A row of glass controls can sit in a
`BackdropGroup`, but only the frosted fallback shares its blur there (see
below). `GlassSurface.faux` never takes the Liquid Glass path.

## Panels

Three profiles (`LiquidGlassProfile`) share the one shader. The **lens** is
the floating control layer: buttons, chips, badges and pills. It bends the backdrop at the rim, lights every edge and shades the
interior a little. The **panel** is for large surfaces: dialogs, sheets, popovers and floating
side panes (`glassModalSurface` builds one). It blurs harder than the lens,
lifts dark backdrop luminance toward a grey (black reads as a dark grey,
brighter colours pass through with their hue), and keeps a discreet rim.
Hover and press do not light it.
The **clear** profile is for slider and segmented thumbs: no blur, a faint
bend.

Panels refract. The edge band is the depth times the corner radius, so a
panel with a 28pt radius has a wide band, and the distortion (0.35) spreads
over it: the bend is soft and wide where the lens's is
tight. Panels do not fringe colour (dispersion is 0 everywhere, as in the kit)
and have no inner glow.

Tint and adaptive tint are per surface role, not per profile, so the
legibility contract holds for all three.

Native AppKit and UIKit views never use any profile.

## Kit mapping

The profiles follow Apple's iOS 27 UI Kit, read from its glass layers over
dark backgrounds. The kit has three glass materials plus a clear one:

| Kit layer | Blur | Saturation | Distortion | Depth | Wash | Shadow | Profile |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Small UI (80x48 capsule) | 6 | 1 | 0.4 | 0.8 | grey 153 at 17%, normal | 0 8 15, black 4% | `lens` |
| Medium UI (r20) | 30 | 1.2 | 0.3 | 0.9 | grey 25 at 30% normal plus 30% luminosity | 0 18 48, black 45% | none yet |
| Large UI (r20) | 30 | 1.2 | 0.3 | 0.9 | grey 25 at 50% normal plus 90% luminosity | 0 18 48, black 45% | `panel` |
| Clear (knob 37x24, segmented thumb) | 0 | 1 | 0.08 | 0.4 | none | none | `clear` |

Small UI is used by buttons, tab bars, toolbars and the edit menu. Large UI is
used by alerts (r34), sheets (r34), menus (r32) and pickers. The kit sets
chromatic aberration to 0 on every layer.

Our values:

| Profile | `blurSigma` | `depth` | `distortion` | `saturation` | `brightness` | `lumaTarget` / `lumaMix` | `shadow` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `lens` | 1.5 | 0.4 | 0.45 | 1.05 | 0.04 | 0 / 0 | 0 8 15, black 4% |
| `panel` | 4 | 0.9 | 0.35 | 1.1 | 0 | 0.24 / 0.55 | 0 18 48, black 45% |
| `clear` | 0 | 0.4 | 0.08 | 1.0 | 0.02 | 0 / 0 | 0 2 8, black 15% (ours) |

The lens blurs less than the kit (sigma 1.5, not 3): on the iPhone capture,
backdrop text stays readable through a disabled button and the capsule adds
no colour, so saturation is 1.05, the brightness lift 0.04, the bend 0.45 and dispersion 0.
At saturation 1.3 and distortion 1.25 a disabled button over a blue stripe
glowed cyan, and an earlier blur of 20 read as frosted plastic. iOS draws no
outline. Zoomed in on the capture, a control's edge is a thin lit line that
fades softly inward, brightest at the upper left and, almost as bright, the
lower right, dark across the other diagonal, with a faint dark contour just
outside. The lens matches it with `rimDiagonal` 1 (a key light from the
upper left, `bottomLight` 0.8 for its reflection on the lower right, so a
capsule's rounded ends catch light too) and `rimFalloff` 1 (a Gaussian of
width `rimWidth` 1.25 at `specular` 0.45, still a third as bright 1.25 pt in
and gone by 2.5 pt, with no inner boundary), plus a tight second shadow
(black at 12%, blur 1.5) for the contour. 0.1.3's top-and-bottom glow,
falling off squared over 1.5 x `rimWidth` 3 at `specular` 0.25, left the
capsule's ends unlit and the edge barely visible; a wider Gaussian of 2.5 pt
at 0.4 read as a milky haze; and a crisp 1 pt rim at `specular` 0.5 with a
0.2 hairline read as a light border drawn around every button. `innerGlow`
stays 0.04. There is no volume shading. The panel's blur (4) and saturation (1.1) were tuned the same way,
sampling the iPhone capture with the lab's `kit_phone` scene, which puts the
dialog and menu over the same stripes as the phone: a stripe behind them
keeps its hue, its edges stay soft bands rather than a glow, and the text
behind is a smudge whose letter shapes still show. Sigma 7 and 12 erased
that text and spread the stripes into glows, and saturation 1.5 deepened
them, none of which the capture shows. The panel's
rim is the same soft glow, wider and fainter (`rimWidth` 5, `specular` 0.22,
`rimHairline` 0, `sideLight` 0.1, `bottomLight` 0.5, `innerGlow` 0.04), with
the edge distortion at 0.35, so a dialog's edge reads calm. Increase
Contrast still draws a visible rim, from `GlassSurface`, on purpose. The kit
is a starting point to tune by eye against the iPhone capture and the previous
render (`tool/glass-diff.sh`), not a target to copy.

`blurSigma` is the kit's blur radius halved: a Gaussian sigma is about half
the radius a design tool shows. The edge band is `depth` times the corner
radius, capped at half the short side (`LiquidGlassUniforms.edgeBandFor`).

The panel's `lumaTarget` and `lumaMix` stand in for the luminosity wash: a luminosity
blend keeps the backdrop's hue and takes the fill's luminance, so the shader
lifts backdrop luminance below `lumaTarget` toward it by `lumaMix` and leaves
the hue alone. Luminance above the target is untouched: an earlier two-way
wash also pulled bright colours down, which with the adaptive tint on top
turned every stripe behind a dialog a muddy dark. The kit's normal-blend part of the wash is the surface tint, which
stays per role. The target (0.24) and share (0.55) are read from the iPhone
capture, where an alert over black is a grey near 0.14 and coloured stripes
behind it keep their hue; the kit's darker grey 25 wash plus our role tint
read as a smoked slab. Near black the wash lifts the backdrop toward the
target, never above it, and every colour a panel draws keeps its ratio
against that grey before the tint is even applied (the legibility test checks
it). The lens's `brightness` lift (0.04) is our tuned value, not
the kit's grey wash.

The kit's lighting is off. Its rim is drawn with stacked shadows that show
through the translucent fill, and the shader's rim terms decode them:

- The hairline ring (spread 0.5, grey 190 on small, spread 0.3, grey 166 on
  large) is `rimHairline`, a light line on every edge. Both kit profiles set
  it to 0: on the iPhone capture no such line shows.
- The side slivers (x of plus and minus 1.25, spread -0.75) are `sideLight`,
  rim light on the left and right edges relative to the top (panel only; the
  lens sets these to 0).
- The small layer's volume shadows are `volumeSide` and `volumeEnds` (panel
  only; the lens sets these to 0). The x of plus and minus 20 shadow (blur 20,
  spread -30, grey 178) lightens the interior toward the sides; the y of plus
  and minus 40 shadow (blur 10, spread -40, grey 25) darkens it toward the top
  and bottom.
- The large layer's ends band (y of plus and minus 4, blur 8, spread -4,
  grey 33) is `volumeEnds` on the panel.
- The large layer's bottom catch-light (white at 20%, y of plus 2, spread
  -1.2) is `bottomLight`.

### Geometry

On Liquid Glass the controls take the kit's sizes. Frosted keeps the sizes it
always had, and every branch sits behind `GlassStyle.of(context)`. The tokens
live in `LiquidGeometry`.

| Widget | Liquid | Frosted |
| --- | --- | --- |
| `GlassButton` | height 34 (kit Medium), capsule; an explicit `height` wins | 48 |
| `GlassChip` | 34, capsule | unchanged |
| `GlassDialog` | radius 34 (kit Alerts), 20 inset and 12 gaps (an iOS alert) | unchanged |
| `GlassPopoverSurface` | radius 32 (kit Menus), one-line `ListTile` rows 48 high | 12 |
| `GlassSheet` | top radius 34 (kit Sheets) | unchanged |
| `GlassButton` | label 17 pt regular, a 20 pt icon, 14 pt side padding; `prominent` fills it with `GlassTheme.accent` | `OutlinedButton`, or `FilledButton` when `prominent` |
| `GlassIconButton` | a 34 circle (SwiftUI's circular glass button; `diameter` for a 44 toolbar circle) in a 44 touch target, both clamped to the row height minus 2 x 4 inset when the parent is shorter | Material `IconButton`: 40 visual, 48 tap target |
| `GlassSlider` | solid white 37x24 knob that turns to glass while dragged (below); a slider using it is widened by the knob so its track keeps its length | plain Material slider |

#### The 44 pt hit target

A 34 pt button is below the 44 pt minimum for a touch target, and padding it
would make the glass taller than the kit draws it. `GlassHitTarget` keeps the
two apart: the glass is laid out at its visual height, centred in an area of at
least `LiquidGeometry.minHitTarget` (44), and a tap in the margin above or below
fires the same `onTap`. The inner control owns the semantics, so the margin adds
none. `GlassButton` wraps itself in it, and `GlassChip` uses the same rule.

The widget is a `RenderShiftedBox`, not a `LayoutBuilder`. It passes the
parent's width constraints through, lets the glass take its natural height from
34 up (so large text grows it instead of clipping), and answers
intrinsic queries itself, so it still works under an `IntrinsicWidth` (the
dialog's button row sizes that way).

#### `GlassSlider`

The kit's slider has no thumb. It has a 37x24 knob that sits on the track:
solid white at rest, as on an iPhone, and a clear glass lens while dragged.
Unset, the active track takes `GlassTheme.accent` (Apple fills it with the
app's tint) and the inactive track `GlassTheme.foreground` at 25%. The Material `Slider` still owns the track and every gesture, with
`SliderComponentShape.noThumb` and `noOverlay` and a theme padding of half a
knob each side. The knob is a separate widget in a `Stack` over it:

- It sits at Material's own thumb centre. A rounded track keeps the centre a
  track radius inside each end, and a discrete slider (`divisions`) travels
  `trackWidth - trackHeight`, which `_knobStart` mirrors from the Material
  slider.
- It is a `PositionedDirectional`, so it follows the slider's text direction
  and works in RTL.
- It is wrapped in `IgnorePointer` and `ExcludeSemantics`: the slider below
  keeps every pointer and accessibility role.
- It scales up on drag (`GlassTokens.pressScale`), driven by
  `onChangeStart` and `onChangeEnd`. A disabled slider (`onChanged` null) draws
  the knob at 0.5 opacity and does not scale.
- With an unbounded width there is no track to place a knob on, so the bare
  slider is drawn.
- It draws the `clear` profile under a white fill at
  `GlassTokens.knobFillOpacity` (1.0); dragging drops the fill so the lens
  shows. Under Reduce Transparency, or with no shader, it stays the white
  knob.
- In keyboard highlight mode a focused slider shows the focus decoration from
  `GlassTheme.focusBuilder`.

The knob cannot be a `SliderComponentShape`. A shape paints on a `Canvas`
handed to it during the slider's paint, and a backdrop filter is a widget layer
(`BackdropFilter` with a fragment shader) that has to be hosted in the widget
tree. A canvas has no way to read what is behind it. So the thumb is hidden and
the lens is a sibling widget.

## When it runs

`LiquidGlassSupport.initialize()` runs once at startup. It loads the shader
on every platform where `ImageFilter.isShaderFilterSupported` (Impeller),
whatever the style, so switching to Liquid Glass needs no restart. A failure
logs `[LiquidGlass] ... using frosted glass` and every surface keeps its
frosted recipe.

`GlassStyle.of(context)`, carried on the app theme, gates the design language:
glass controls instead of Material ones. `GlassSurface` takes the Liquid Glass
recipe only when `GlassStyle.of(context)` and `LiquidGlassSupport.available`
are both true. Without the shader, Liquid Glass means the design language on
the frosted recipe. `GlassSurface.control` and the unnamed constructor then
pick the recipe:

- Reduce Transparency on: an opaque fill, no backdrop pass. On Liquid Glass
  the opaque fill keeps the profile's shadow.
- Shader loaded: Liquid Glass, with a stronger tint and a visible rim under
  Increase Contrast.
- Otherwise: the frosted recipe.

Flutter does not expose Reduce Transparency or Increase Contrast, so the
package's iOS and macOS plugin reports both flags. `GlassAccessibilityHost`
mounts once near the app root, queries them once, follows native pushes and
re-queries on app resume; `GlassAccessibilityScope` carries the value to the
glass below. The channel is `liquid_glass_lens/accessibility`. The plugin
answers the method `query` with `{reduceTransparency: bool, increaseContrast:
bool}`, and pushes the same map with the method `changed` whenever either flag
changes.

## OSD

A video overlay's surfaces (`GlassSurface` with an `osdRole`) follow
`OsdGlass.of(context)`, which returns one of three `OsdGlassMode`s. Call sites
do not choose; they build the same widgets and the surface picks the recipe.

| Mode | When | Renders |
| --- | --- | --- |
| `off` | Liquid Glass off, any platform but iOS and macOS, web, or Reduce Transparency | The surface without glass |
| `sampled` | iOS or macOS when the video is a Flutter texture, and the shader is loaded | `LiquidGlassFilter`: the shader over the video |
| `dry` | iOS or macOS native video surface, or no shader on iOS and macOS | `DryLiquidGlass`: no backdrop pass |

`resolveOsdGlassMode` holds the rule and its tests pin it. `OsdRole.pill`
takes `LiquidGlassProfile.osdPill`, `osdPillTintOpacity` and the surface's
adaptive max; `OsdRole.panel` takes `LiquidGlassProfile.osdPanel` and
`osdPanelTintOpacity`. A surface built with the kit's `lens` or `panel` is
given the OSD profile for its role; any other profile is kept. The OSD
profiles are 0.1.0's lens and panel (blur 20 and 15, panel wash two-way
toward 0.1 at 0.3, `lumaPull` 1), and OSD glass reads its adaptive luma on
0.1.0's 12 pt grid (`osdAdaptiveRadius`) with the shared ramp. So retuning the
kit's controls and panels toward iOS never moves the OSD, whose translucent
whites and status tones over moving video are rated separately.

On macOS (`AppKitView`) and iOS (`UiKitView`) a video player may draw to a
native platform view that the shader cannot sample. That is the only reason
`dry` exists: Flutter still composites its layers over the platform view with
normal alpha, so a translucent surface and a scrim work, and only the backdrop
sample is lost. A playback that falls back to the texture path flips to
`sampled`.

The surface-output flag reaches `OsdGlass.of` through `OsdGlassScope`, an
inherited widget, which the app mounts above its navigator. It has to live at
the app level because sheets, dialogs and pickers opened from the overlay are
separate routes: a scope inside the player screen would not reach them, and
they would render `sampled` over a video they cannot sample.

**Dry glass.** `DryLiquidGlass` paints a fixed tint, the top and bottom catch
light, a rim lit at the top and bottom, and the press glow, from the same
profile as the shader. It has no blur, no bend and no adaptive tint, so its
tint must hold over every grey the video can show. The tints
(`GlassTokens.dryTintOpacity` 0.70 for pills, which draw white as faint as 0.80
alpha: 4.5:1 over pure white, and `dryPanelTintOpacity` 0.85 for panels, which
also draw status tones and secondary text) are set by the legibility sweeps
in `liquid_glass_legibility_test.dart`, not by eye. The catch light's peak,
`dryCatchLightAlpha`, is a tuned value that still keeps those ratios. Tune the
shape of the rim and light by eye; change an alpha only with the sweep.

**The scrubber.** Keep the track, the thumb, the timecodes and the subtitles
off glass. A scrubber and a volume slider should keep a Material white thumb in
every mode: a clear knob over the white played track refracts white into white
and vanishes.

Adjacent buttons can share one pill around a `Row`, which keeps the visible
glass on a phone to a handful of surfaces (each lens costs two backdrop
passes, see "Two backdrop passes"). The lab's `osd` scene shows both glass
modes over a bright and a dark frame (see "Visual diff"). White glyphs must
clear 4.5:1 and icons 3:1 over greys 0 to 1 in every glass mode; fix tokens,
never thresholds.

## The scroll edge

`GlassSurface(liquidScrollEdge: true)` is not a full glass surface. It is a
scroll edge band: a backdrop blur (`GlassTokens.scrollEdgeBlurSigma`) under a
vertical gradient of the ground colour, `scrollEdgeTopOpacity` at the top and
over the first 60% of the height, fading to `scrollEdgeBottomOpacity` at the
bottom, with no rim and no refraction. Content scrolls under it and dissolves
into the bar instead of meeting a hard edge. The chips and buttons placed on
it are ordinary glass controls. Reduce Transparency still gets the opaque
fill, and Increase Contrast adds `highContrastTintBoost` to both ends.

## Two backdrop passes

`RenderLiquidGlass` pushes two nested `BackdropFilterLayer`s. The outer one
blurs; the inner one runs `ImageFilter.shader` on the blurred result.
Composing the two with `ImageFilter.compose` shifted the shader's
coordinates (the rim landed inset on the right and bottom only), so they stay
separate. Each surface costs two backdrop passes.

The blur never takes the `BackdropGroup` key while the shader is loaded. A
grouped blur reads the group's shared backdrop, and the lens nested in it
then no longer finds the surface centred in its input. On an iPhone this
washed grouped controls out to a flat light grey, drew a white half disc in
one action circle, and left the highlights in place while the content
scrolled. Ungrouped surfaces in the same scroll view rendered correctly.
`flutter test` cannot render the lens, so `liquid_glass_filter_test.dart`
checks the layer's key instead. The frosted fallback has no lens and still
shares the group's pass.

## The shader's coordinate assumption

The inner layer's input is the blurred backdrop under the surface, and the
shader assumes the surface fills it, centred. The lab's grid mode proves it:
the rim must sit on the clip edge on all four sides. Re-check it after a
Flutter upgrade.

## Tint and legibility

Each role has a base tint and an adaptive maximum. For each pixel the shader
reads the brightest luma of the blurred backdrop in a 3x3 grid centred on it,
`adaptiveRadius` apart. It takes the maximum, not the mean, so a bright
patch under a glyph always raises the tint there. The tint alpha then moves
from the base (dark content) to the maximum (bright content) with a
smoothstep between `adaptiveLumaLow` (0.15) and
`adaptiveLumaHigh` (0.9). Modal and control glass ramp later and more
steeply, between 0.4 and 0.7 (`modalAdaptiveLumaLow`/`High`,
`controlAdaptiveLumaLow`/`High`), passed through
`GlassSurface.liquidAdaptiveLumaLow` and `liquidAdaptiveLumaHigh`: their
labels need no tint until the backdrop passes about 0.4, and the shared
ramp's early start darkened a button over any coloured stripe for nothing.
Each is the latest ramp its sweep allows. A surface that passes
`adaptiveTintMax` null keeps a fixed tint. The values live in `GlassTokens`.

| Role | Base | Adaptive max |
| --- | --- | --- |
| Chrome | `chromeTintOpacity` 0.3 | `chromeAdaptiveMax` 0.9 |
| Modal | `modalTintOpacity` 0.05 | `modalAdaptiveMax` 0.85 |
| Control | `controlTintOpacity` 0.04 | `controlAdaptiveMax` 0.65 |

The base tints are as low as the sweeps below allow, so glass over dark
content is nearly clear, as Apple's is; the adaptive maximum is what keeps
labels legible over bright content. A disabled `GlassButton` keeps the control
base and does not adapt: its label is meant to fade into the glass. OSD
surfaces keep their own heavier bases (`osdPillTintOpacity` 0.2,
`osdPanelTintOpacity` 0.35), because the OSD draws translucent whites and
status tones that the kit's controls do not.

The frosted fallback of `GlassSurface.control` cannot adapt, so it fills at
`controlAdaptiveMax`, the alpha white control labels are rated at over
pure white.

Contrast is lowest at mid-luma, so white is not the worst backdrop: the
contrast bottoms out where the ramp has only just started. `liquidAdaptiveAlpha`
in `liquid_glass_adaptive.dart` reproduces the shader's curve, and
`liquid_glass_legibility_test.dart` uses it to sweep grey backdrops from 0 to 1
in steps of 0.05 for every theme and role (text 4.5:1, secondary text and
control icons 3:1, white control labels such as the glass buttons
4.5:1). A grey's shader luma equals its value, and the brightest nearby luma
is what the curve takes, so the sweep is the worst case under a glyph. The
shader lifts the backdrop by the profile's `brightness` before tinting while
the tint alpha still reads the unlifted luma, so the test lifts each grey the
same way.
Change the curve in the shader and in `liquidAdaptiveAlpha` together.

Modal glass has its own sweep. On iOS an alert or menu stays nearly clear and
takes its legibility from the blur and the labels: a white title and
translucent white secondary text (`secondaryLabel`), not a dark wash. The
kit does the same. A liquid `GlassDialog` draws its content in the foreground
at `glassSecondaryAlpha` (0.65) instead of the solid `foregroundSecondary`,
and the modal sweep rates text at 4.5:1 and that vibrant secondary at 3:1,
composited over the glass, with the modal base (0.05) and the modal ramp.
The luma the ramp reads is the blurred backdrop's, so thin bright detail
behind a panel counts for little and only broad bright areas raise the
tint. The OSD panel shares the panel profile but keeps the shared ramp and
its own base, because it draws solid status tones and translucent whites
that the sweep above does not cover.

The app's own content on modal glass (a sheet's rows, a menu's items) draws
its own colours, and a solid secondary grey picked for opaque surfaces can
fall under 3:1 on glass this clear. `GlassTheme.modalContentBuilder` wraps
that content while the glass renders as Liquid Glass, so an app can lighten
its secondary text there, as iOS brightens `secondaryLabel` on glass. The
sheet, dialog and popover apply it through `GlassModalContent`; wrap the
child of an app's own modal glass surface in `GlassModalContent` too.
Frosted, unavailable and Reduce Transparency glass is denser and skips it.

Over bright content the glass still darkens more than an iPhone's does, and
this is the contract, not a tuning gap. On the capture a blue stripe behind
the alert and a gold stripe behind the badge keep nearly their own colour,
and white labels over them measure about 2.6:1 and 2.5:1. Holding 4.5:1
means darkening those colours to roughly half their luminance, so the kit's
chips, badges and panels read darker there. The shader also takes the
brightest luma in its 3x3 grid, so white text behind a control raises the
tint wherever it passes under the label; the phone does not.

## Running the lab

`tool/lab/` is a small Flutter app that draws the kit over test backdrops. To
drive it interactively, from `tool/lab/`:

    flutter run -d macos

On Linux, `tool/glass-diff.sh` builds and renders the lab for you (see
"Visual diff"). To render one scene headless by hand, from `tool/lab/`:

    xvfb-run -a -s "-screen 0 2560x1800x24" env GDK_SCALE=2 \
      flutter run -d linux --dart-define=LAB_SNAPSHOT=/tmp/lab.png

`GDK_SCALE=2` gives a 2x device pixel ratio. Add `LAB_GRID=true` for the
grid, `LAB_SCROLL=<px>` to scroll the backdrop first and
`LAB_SCENE=<grid|artwork|panel|osd|kit>` to pick a scene. Three more scenes
stay out of the visual diff: `hero` (the README hero), `kit_backdrop` (the
kit's backdrop with no controls, what `tool/compare_native` draws over) and
`kit_phone` (the liquid kit at the iPhone app's positions, with the dialog
and menu stacked, for `compare-controls.png`). Every `LAB_*` value may come
from the environment as well as `--dart-define`.

## Visual diff

Unit tests cannot see pixels (`flutter test` has no Impeller), and values that
match a reference kit can still look worse than the previous render, because
nothing compared them. Any change to the shader, the profiles, the tokens or
the render objects needs a before/after render.

    tool/glass-diff.sh [--base <ref>] [--out <dir>]

renders the lab twice, against the package at `--base` (default: the merge
base with `origin/main`, else `main`) and in the working tree. Both sides run
the working tree's lab, so only the package differs; when that lab does not
build against the base's package, the before side runs the base's own lab
and the script says so. Five scenes: `grid` (flat colour, a
white strip and the scroll edge), `artwork` (controls over painted
poster-like art), `panel` (a dialog and a floating side pane), `osd` (a video
overlay over a bright and a dark frame, each as sampled and as dry glass) and
`kit` (every kit widget). It writes before, after, side-by-side and pixel-diff
images per scene under `build/glass-diff/` and prints `<scene>: <N> pixels
changed`. When the base lacks a lab file a scene needs, that scene is reported
as new rather than diffed.

Both sides render in the pinned environment of `flake.nix` (see
[`doc/screenshots.md`](screenshots.md)), which the script enters through
`nix develop`. On a pull request, CI runs it against the base and keeps one
comment with the counts and the side-by-side images.

A refactor's evidence is a zero count in every scene. For a visual change,
look at the images and put the side-by-side in the pull request.

## Tests

`flutter test` has no Impeller, so tests drive the structure, not the
pixels: set `LiquidGlassSupport.debugOverride = true` to select the recipe
(the render object then pushes the blur alone). Pump under a `ThemeData` with
`GlassStyle(liquid: true)` (or `false`) and a `GlassTheme` to choose glass or
Material controls (`test/test_utils/glass_test_theme.dart`). Reset
`debugOverride` in `tearDown`. `liquid_glass_legibility_test.dart` computes
text and icon contrast from the tokens.

## Controls

The control layer is a small set of widgets under `lib/src/kit/`. Each one
renders glass when `GlassStyle.of(context)` is true, and falls back to a plain
Material widget otherwise.

| Control | Use | With Liquid Glass off |
| --- | --- | --- |
| `GlassIconButton` | Floating back and close buttons over imagery | `IconButton` |
| `GlassButton` | A secondary action over content; `prominent: true` for the primary one | `OutlinedButton`, or `FilledButton` when prominent |
| `GlassBadge` | A small label over artwork | The `fallbackDecoration` you pass |
| `GlassChip` | Sort and filter chips; `chipKey` keys the inner chip so tests can read it | `ChoiceChip`, or `FilterChip` with `multiSelect` |
| `GlassDialog` | In-app dialogs | `AlertDialog` |
| `showGlassSheet` | In-app bottom sheets | `showModalBottomSheet` with the caller's arguments |
| `GlassPopoverSurface` | Popovers and menus | Elevated Material card |
| `GlassSlider` | A slider with a clear glass knob | Plain Material slider |

Control-role glass (`GlassSurface.control`) casts the lens profile's shadow
(`LiquidGlassProfile.lens.shadow`), so it lifts off the content behind it. A
row of circles can use `grouped: true` inside one `BackdropGroup`, and a
selected-segment capsule can sit behind plain labels.

Glass controls wrap `GlassInteraction`, which supplies the press swell and
the macOS hover highlight. Sheets and popovers use `glassEmergence`: a scale
from 0.9 plus a fade, or the fade alone when Reduce Motion is on. A sheet grows
from its opener only when `origin` is passed. Dialogs go through plain
`showDialog` and do not. `GlassIconButton` adapts its diameter to short rows
(a 40 point title row), keeping 4 points of clearance above and below.

An app's own content buttons (`FilledButton`, `OutlinedButton` and the like)
can be capsules with no ripple under Liquid Glass; that is a `ThemeData`
choice, keyed on `GlassStyle`.

A widget shown inside a sheet must not paint its own opaque root surface on
Liquid Glass, or it hides the glass behind it. Check `GlassStyle.of(context)`
and drop the background there.

## Clear and Tinted

iOS 26.1 added a Clear/Tinted Liquid Glass setting (Settings, Display &
Brightness). Apple applies it automatically to system glass, but no public
UIKit or AppKit API reports the user's choice: none was found in Apple's
documentation or in the UIAccessibility bindings as of iOS 26.2. Our shader
cannot follow it, so it ships one look tuned to the default. If Apple exposes
the value, add it to the `query` reply and `changed` push of the
`liquid_glass_lens/accessibility` channel and select a higher base-tint token
set for Tinted.
