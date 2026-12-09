## 0.3.0

Control glass (`LiquidGlassProfile.lens`: buttons, chips, badges, pills) is
fitted by least squares to SwiftUI's glass buttons over 54 flat grounds,
measured, not tuned by eye (`tool/compare_native/fit`). The lab render
matches the macOS capture at 0.9 of a level rms over every pixel of the
24 grey grounds, and a real iPhone capture within 2.4 levels.

- The fill is darker over dark content and lighter over light content than
  0.2: black maps to 32 (was 67) and white to 183 (was 207), on a curve
  that bows up (`frostCurve`). Colour is boosted over dark content and kept
  over light (`frostChromaLight`).
- A sharper line of light on the top and bottom edges with a shorter glow
  (`rimExponent`), weaker over light content (`lightDimTop`,
  `lightDimBottom`), a slight darkening toward the rim (`dome`) and inside
  the bottom edge (`bottomShade`, `bottomShadeWidth`) over light content,
  and faintly lit sides instead of a dark hairline.
- The rim bends the backdrop as an iPhone's does, measured from striped
  grounds at four phases a point apart: inward by 0.68 of the corner
  radius at the edge, easing as `(1 - t)^2.55` across 0.543 of it
  (`depth`, `distortion`, the new `lensExponent`), so the bend grows with
  the control. 0.2 bent 0.18 of the radius over 0.4 of it.
- The glass keeps 30.5% of the backdrop's detail, as native glass does: a
  second backdrop pass blends in the backdrop averaged across the glass
  (`sharpWeight`, `wideSigma`). Stripes of greys 30 and 225 read 102/138
  under it; the iPhone reads 101/137, and 0.2 read 59/175.
- A dragged `GlassSlider` knob is a lens again: it drew only its shadow,
  since the clear knob handed the glass no child to paint. Held, it now
  grows to 1.5 times its size and magnifies the track 1.4 times, as iOS
  26's does (`LiquidGlassFilter.zoom`). Those two figures are estimates:
  the system composites the native held knob, so no in-app capture sees it.
- A tighter, lighter shadow cast only outside the glass
  (`shadowUnderGlass: false`), so the glass no longer frosts its own
  shadow.
- New `LiquidGlassProfile` fields default to 0.2's behaviour; the other
  profiles are unchanged and stay single-pass. `LiquidGlassUniforms.toFloats`
  writes 13 more floats and takes the pass; the shader uses 15 of Metal's
  31 buffer slots. Control glass costs three backdrop passes instead of two.

## 0.2.1

- Liquid Glass renders on iOS and macOS again. 0.2.0's six new uniforms
  took the shader to 33, and impellerc's Metal output binds each uniform to
  its own buffer slot, past Metal's 31: the pipeline never built, so every
  glass surface drew nothing and each frame retried it, which made the app
  lag. The shader now packs its floats four to a `vec4` (11 slots), in the
  same order, so `LiquidGlassUniforms` and the rendered pixels are
  unchanged. A test holds the shader to Metal's limit.

## 0.2.0

Kit glass is retuned against pixel measurements of the iPhone capture in
`tool/compare_native` (each control and panel diffed against the backdrop).

- Buttons, chips, badges, dialogs, sheets, popovers and menus frost the
  backdrop the way iOS does: its luminance is pulled toward a light grey
  and its colour kept, so dark content lifts and bright content dims,
  instead of a dark adaptive tint that turned controls into smoked slabs.
  The blur is lighter (sigma 0.75 on controls, 2.5 on panels).
- The edge is a thin line at the top and bottom with a smooth glow that
  fades inward over a few points, and a dark hairline on the left and
  right, in place of a wide band. Panels cast a much lighter shadow.
- White labels on kit glass hold 4.5:1 over backdrops up to luma 0.35
  (controls) and 0.4 (panels): an app's own dark background. Over brighter
  content they follow iOS rather than WCAG. `GlassTokens.controlTintOpacity`
  and `modalTintOpacity` are 0, and control and modal glass no longer
  adapt. The frosted fallback, the thumbs and the OSD are unchanged.
- Prominent glass (a prominent button, a selected chip) frosts its colour
  toward a light grey in proportion to its saturation, as iOS draws
  `glassProminent`: system blue reads (68, 152, 245), as on the iPhone,
  and white stays white.
- A dialog's action row gives back the 5 pt its buttons' 44 pt touch
  targets add above and below the 34 pt glass, so the buttons sit where
  iOS puts them and the dialog is no taller than the native alert.
- `LiquidGlassProfile` takes `frostTarget`, `frostMix`, `frostChroma`,
  `rimFalloff`, `sideShade` and `innerGlowWidth` (all optional; their
  defaults draw as before). The shader takes six more uniforms after
  `uLumaPull`.
- The lab's `kit_phone` scene draws its backdrop text in the same font as
  the backdrop the iPhone draws over, so `compare-controls.png` compares
  like with like.

## 0.1.3

- `GlassTheme.modalContentBuilder` wraps the app content on modal glass (the
  sheet, dialog and popover panel) while it renders as Liquid Glass. 0.1.1's
  modal glass is nearly clear, and an app's solid secondary text, picked for
  opaque surfaces, can fall under 3:1 over a mid-grey backdrop; the builder
  is where an app lightens it, as iOS brightens secondary labels on glass.
  Frosted, unavailable and Reduce Transparency glass skips it.
- `GlassModalContent` applies the builder, for an app's own modal glass
  surface. `glassModalSurface` wraps its child in it.
- `GlassContentBuilder`, the builder's type, is exported.

## 0.1.2

- Video player chrome keeps 0.1.0's glass. 0.1.1's clearer lens and panel
  reached OSD surfaces (`GlassSurface` with an `osdRole`) too, and their
  status tones and translucent whites lost contrast over mid-grey video. OSD
  pills and panels now take the new `LiquidGlassProfile.osdPill` and
  `osdPanel`, 0.1.0's values, in place of the kit's `lens` and `panel`, and
  read their adaptive luma on 0.1.0's 12 pt grid
  (`GlassTokens.osdAdaptiveRadius`). Buttons, chips, dialogs, sheets and
  popovers keep the 0.1.1 look.
- `LiquidGlassProfile.lumaPull` (optional, default 0) sets how much of the
  luminosity wash also pulls bright backdrop down: 0 lifts only, as the
  kit's panel does; 1 is 0.1.0's two-way wash, which `osdPanel` uses.
- `LiquidGlassFilter` and `LiquidGlassUniforms` take an optional
  `adaptiveRadius`.

## 0.1.1

The Liquid Glass kit retuned against a capture of SwiftUI's own glass
controls on an iPhone (`doc/images/compare-controls.png`). The frosted branch
(`GlassStyle(liquid: false)`) and `DryLiquidGlass` are unchanged.

- Clearer, calmer glass. The lens profile blurs at sigma 1.5 (was 20) with
  saturation 1.05, a gentler bend (0.45) and no colour fringe, and the
  control role's base tint is 0.04 (was 0.2). Control glass adapts between
  backdrop luma 0.4 and 0.7 (`GlassTokens.controlAdaptiveLumaLow` and
  `controlAdaptiveLumaHigh`), so a button over dark or mid content shows it
  through, as on iOS, and white labels still keep 4.5:1 over bright
  content.
- No drawn outline. The shader's rim light now fades inward from the edge
  instead of drawing a 1 pt line, and the lens and panel profiles light only
  the top and bottom, as a soft glow (lens `rimWidth` 3, `specular` 0.25;
  panel `rimWidth` 5, `specular` 0.22; `rimHairline` 0 on both). Increase
  Contrast keeps its visible rim.
- Clearer panels. Dialogs, sheets and popovers blur at sigma 4 (was 15)
  with saturation 1.1 and a gentle edge bend (0.35). The modal
  base tint is 0.05 (was 0.35) and its adaptive tint ramps later, between
  backdrop luma 0.4 and 0.7 (`GlassTokens.modalAdaptiveLumaLow` and
  `modalAdaptiveLumaHigh`, passed through the new
  `GlassSurface.liquidAdaptiveLumaLow` and `liquidAdaptiveLumaHigh`). The
  luminosity wash now only lifts: black behind a panel becomes a dark grey
  (toward 0.24 at 0.55) and brighter colours pass through with their hue,
  instead of a dark smoked panel.
- A liquid `GlassDialog` draws its content as vibrant secondary text, the
  foreground at `GlassTokens.glassSecondaryAlpha` (0.65), as iOS's
  `secondaryLabel`, instead of `GlassTheme.foregroundSecondary`. The
  legibility sweep rates it at 3:1 over modal glass, and text at 4.5:1.
- `GlassButton(prominent: true)` fills the capsule with `GlassTheme.accent`,
  Apple's `glassProminent` button, and is a `FilledButton` on Frosted. The
  new `GlassTheme.onAccent` sets its label; unset, it is white on a dark
  accent and `background` on a light one.
- Glass buttons take SwiftUI's metrics: a 17 pt regular label, a 20 pt icon and
  14 pt side padding. A disabled glass button stays clear and fades its label to 40%
  unless the theme sets `foregroundDisabled`.
- A selected chip and a prominent fill are solid (`prominentTintOpacity`
  1.0, was 0.85). Chip labels are 16 pt regular.
- `GlassIconButton` draws a 34 pt circle (SwiftUI's circular glass button)
  inside its 44 pt touch target; the margin still taps. The new `diameter`
  parameter restores a 44 pt circle where a toolbar wants one.
- `GlassSlider`'s knob is solid white at rest and turns to clear glass while
  dragged, as Apple's does (`knobFillOpacity` 1.0). Unset, the active track
  takes `GlassTheme.accent` and the inactive one a faint foreground.
- `GlassDialog` on Liquid Glass uses an iOS alert's 20 pt inset and 12 pt
  gaps; `GlassPopoverSurface` sets one-line `ListTile` rows to 48 pt.
- The adaptive tint samples its 3x3 grid 6 pt apart (was 12), so it darkens
  the glass only near bright content.
- OSD surfaces keep their previous tints through the new
  `GlassTokens.osdPillTintOpacity` (0.2) and `osdPanelTintOpacity` (0.35);
  they share the lens and panel profiles, so their blur and rim follow the
  changes above.

## 0.1.0

Initial release.

- `LiquidGlassFilter`, a refracting lens shader with adaptive tint, specular
  rim, volume shading and a press glow, and `DryLiquidGlass` for surfaces that
  cannot sample their backdrop.
- `GlassSurface`, `GlassStyle` and `GlassTheme`: glass surfaces that fall back
  to a frosted recipe where the shader is unavailable.
- A control kit: `GlassButton`, `GlassIconButton`, `GlassChip`, `GlassBadge`,
  `GlassSlider`, `GlassDialog`, `showGlassSheet` and `GlassPopoverSurface`.
- `GlassAccessibilityHost`, with an iOS and macOS plugin that reports Reduce
  Transparency and Increase Contrast.
- Origin: extracted from the Mydia player.
