## Unreleased

- Glass buttons, chips and badges glow softly at the edge, as iOS draws
  them: the lens profile's rim is lit along a diagonal (upper left, with a
  reflection on the lower right) and fades inward with a Gaussian falloff,
  a thin luminous edge rather than a faint band along the top and bottom.
  A tight second shadow gives the faint dark contour the iPhone shows.
  Dialogs, sheets, menus, thumbs and the OSD keep their rim.
- `LiquidGlassProfile.rimDiagonal` and `rimFalloff` (optional, default 0)
  select the diagonal light and the Gaussian falloff. The shader takes two
  more uniforms after `uLumaPull`.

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
