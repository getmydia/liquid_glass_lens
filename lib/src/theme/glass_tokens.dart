import 'package:flutter/animation.dart';

/// Interaction, tint, adaptive, scroll-edge and size tokens for Liquid Glass,
/// read by `LiquidGlassUniforms` and `GlassSurface`. Lengths are logical
/// pixels; the uniforms scale them by the device pixel ratio.
///
/// The material itself (blur, depth, distortion, saturation, rim and volume
/// light) lives in `LiquidGlassProfile`.
abstract final class GlassTokens {
  // ---------------------------------------------------------------------------
  // Dry glass
  //
  // Dry glass is the macOS native video surface, where no backdrop can be
  // sampled. There is no luma to adapt to, so these are fixed.
  // ---------------------------------------------------------------------------

  /// Opacity of the OSD tint on dry glass. Pills draw white at 0.80 to 1.0
  /// alpha, so the limit is white at 0.80 over pure white video. Smallest
  /// multiple of 0.05 that keeps every one at 4.5:1: at 0.65 the 0.80 white
  /// measures 4.14:1, at 0.70 4.82:1 (full white 6.4:1). Set by the "OSD dry"
  /// sweep in `liquid_glass_legibility_test.dart`, not by eye.
  static const double dryTintOpacity = 0.70;

  /// Opacity of the OSD tint on dry panels (cards, sheets, dialogs, stats).
  /// Panels also carry status text and icons: the text needs 4.5:1 and the
  /// icons 3:1, and no backdrop adapts, so the fixed tint must clear them.
  /// Smallest multiple of 0.05 that does: 0.80 leaves the status text at
  /// 4.25:1 and the icons at 2.57:1, 0.85 gives 5.08:1 and 3.08:1.
  static const double dryPanelTintOpacity = 0.85;

  /// Peak alpha of the white top and bottom catch light on dry glass, painted
  /// under the content. A tuned value, not the limit: with the pill tint at
  /// 0.70 the faintest glyph (white at 0.80) still clears 4.5:1 with it at
  /// 0.06.
  static const double dryCatchLightAlpha = 0.06;

  /// Peak alpha of the press glow on dry glass. The shared [pressGlow] lifts a
  /// pressed pill's fill enough to drop 80% white text under 4.5:1; dry glass
  /// has a fixed tint under the glyph, so it gets its own, the largest 0.01
  /// step that holds: 0.03 passes the pressed sweep, 0.04 leaves the 0.80
  /// white at 4.43:1 over white video.
  static const double dryPressGlow = 0.03;

  /// Opacity of `GlassSlider`'s white knob: at rest (Apple's knob is solid
  /// white and turns to glass only while dragged), and wherever there is no
  /// shader to refract with (a missing shader program, Reduce Transparency).
  static const double knobFillOpacity = 1.0;

  // ---------------------------------------------------------------------------
  // Liquid Glass
  // ---------------------------------------------------------------------------

  /// Extra specular while hovered (macOS) or pressed.
  static const double hoverSpecularBoost = 0.2;
  static const double pressSpecularBoost = 0.35;

  /// Backdrop luma range over which the tint rises from its base alpha to
  /// its adaptive max (smoothstep).
  static const double adaptiveLumaLow = 0.15;
  static const double adaptiveLumaHigh = 0.9;

  /// Spacing of the local luma taps the adaptive tint reads (logical px).
  /// The shader takes the brightest of a 3x3 grid this far apart, centred
  /// on each pixel.
  static const double adaptiveRadius = 6.0;

  /// Glow under the finger while pressed, and its radius as a fraction of
  /// the surface's shorter side.
  static const double pressGlow = 0.18;
  static const double pressGlowRadius = 0.9;

  /// Resting position of the press and hover glow, as a fraction of the
  /// surface. The rim no longer follows it.
  static const Offset lightRest = Offset(0.25, 0.0);

  // Base tint per role (over a dark backdrop) and the adaptive max the
  // shader raises it to over a bright one. The luma is the brightest nearby,
  // so it is the worst case under a glyph.
  static const double chromeTintOpacity = 0.3;

  /// Modal glass on Liquid Glass adds no tint: the panel profile's frost is
  /// the fill, as on iOS.
  static const double modalTintOpacity = 0.0;

  /// Control glass on Liquid Glass adds no tint: the lens profile's frost
  /// is the fill, as on iOS. White labels hold 4.5:1 over dark and mid-dark
  /// backdrops, not over bright ones; see `liquid_glass_legibility_test.dart`.
  static const double controlTintOpacity = 0.0;
  static const double chromeAdaptiveMax = 0.9;
  static const double modalAdaptiveMax = 0.85;
  static const double controlAdaptiveMax = 0.65;

  /// The luma range modal glass (dialogs, sheets, popovers) adapts over. A
  /// panel reads the blurred backdrop, so the luma is a local average, and its
  /// labels are white and vibrant white (see [glassSecondaryAlpha]), which
  /// hold their ratios over a lighter backdrop than a solid grey does. So
  /// the tint stays near its clear base over mid tones and rises late, over
  /// bright fields. Set by the modal sweeps in
  /// `liquid_glass_legibility_test.dart`.
  static const double modalAdaptiveLumaLow = 0.4;
  static const double modalAdaptiveLumaHigh = 0.7;

  /// The luma range control glass (buttons, chips, badges) adapts over. The
  /// shared ramp starts darkening at 0.15, long before a white label needs
  /// it, which turned a button over any coloured backdrop into a dark slab
  /// where iOS keeps it clear. This one stays at the clear base until the
  /// white-label sweep in `liquid_glass_legibility_test.dart` first needs a
  /// tint, then rises as steeply as that sweep allows.
  static const double controlAdaptiveLumaLow = 0.4;
  static const double controlAdaptiveLumaHigh = 0.7;

  /// The toolbar's scroll edge band: a plain blur under a ground gradient,
  /// opaque enough for the title at the top, clearer where the chips sit.
  static const double scrollEdgeBlurSigma = 20.0;
  static const double scrollEdgeTopOpacity = 0.8;
  static const double scrollEdgeBottomOpacity = 0.35;

  /// How far a prominent control's colour is frosted toward
  /// [prominentFrostColor]. Measured on the iPhone capture: SwiftUI's
  /// `glassProminent` button in system blue (10, 132, 255) draws as
  /// (70, 150, 245).
  static const double prominentFrost = 0.3;
  static const Color prominentFrostColor = Color(0xFFD2C8DC);

  /// Opacity of a prominent control's fill: a selected chip, a prominent
  /// button. Apple draws both as a solid fill on the glass.
  static const double prominentTintOpacity = 1.0;

  /// Added to the tint opacity when Increase Contrast is on.
  static const double highContrastTintBoost = 0.15;

  /// Rim alpha drawn as a border when Increase Contrast is on.
  static const double highContrastRimAlpha = 0.6;

  /// Press feedback: scale, drag stretch, and timing.
  static const double pressScale = 1.04;
  static const double pressStretch = 2.0;
  static const Duration pressDuration = Duration(milliseconds: 180);

  /// A held slider knob grows by [sliderHeldScale] and magnifies what is
  /// under it by [sliderHeldZoom], as iOS 26's does. Not measured: the
  /// native held knob is composited by the system, so an app's own snapshot
  /// never sees it grown.
  static const double sliderHeldScale = 1.5;
  static const double sliderHeldZoom = 1.4;
  static const Duration sliderHeldDuration = Duration(milliseconds: 220);

  /// Easing for the press swell: a slight overshoot before it settles.
  static const Curve pressCurve = Curves.easeOutBack;

  /// Touch target of a floating glass icon button: 44, Apple's minimum.
  static const double iconButtonSize = 44.0;

  /// Diameter of the glass circle a floating icon button draws inside its
  /// [iconButtonSize] touch target: 34, SwiftUI's circular glass button.
  static const double iconButtonGlassSize = 34.0;

  /// Clearance kept above and below a glass icon button in a short row.
  static const double iconButtonInset = 4.0;

  /// Opacity of secondary text on Liquid Glass panels (a dialog's content):
  /// the theme's foreground, translucent, so it takes on the glass's colour
  /// as Apple's vibrant secondary label does. Translucent white is always
  /// lighter than the glass under it, so it keeps more contrast over a
  /// lighter backdrop than a solid grey would; the modal sweep in
  /// `liquid_glass_legibility_test.dart` rates it at 3:1.
  static const double glassSecondaryAlpha = 0.65;

  /// Minimum width of a glass dialog, matching Material's AlertDialog.
  static const double dialogMinWidth = 280.0;

  // ---------------------------------------------------------------------------
  // Frosted fallback
  //
  // What a tinted `GlassSurface` paints off Liquid Glass, or where the shader
  // is unavailable: a plain backdrop blur under a translucent fill.
  // ---------------------------------------------------------------------------

  /// Blur behind a frosted control.
  static const double chromeBlurSigma = 10.0;

  /// Blur behind modal surfaces: popovers, sheets, dialogs.
  static const double modalBlurSigma = 8.0;

  /// Default fill opacity of a tinted surface off Liquid Glass.
  static const double chromeFillOpacity = 0.8;

  /// Fill opacity of modal surfaces.
  static const double modalFillOpacity = 0.6;

  /// Alpha of the theme border drawn around a modal surface.
  static const double modalBorderAlpha = 0.2;

  /// A faint white edge highlight: the faux surface's rim.
  static const Color rimColor = Color(0x14FFFFFF); // white @ ~0.08

  /// Rim and hairline width.
  static const double rimWidth = 1.0;

  // ---------------------------------------------------------------------------
  // OSD
  // ---------------------------------------------------------------------------

  /// The tint of an OSD-role surface (`GlassSurface.osdRole`) on sampled and
  /// dry glass: a warm near-black, fixed because the OSD sits over video, not
  /// the app ground.
  static const Color osdTint = Color(0xFF0C0B0A);

  /// Base tint of an OSD pill (`OsdRole.pill`) on sampled glass. The OSD
  /// draws white as faint as 0.80 alpha over video, so it keeps a heavier
  /// base than [controlTintOpacity]; the "OSD sampled" sweep in
  /// `liquid_glass_legibility_test.dart` sets it.
  static const double osdPillTintOpacity = 0.2;

  /// Base tint of an OSD panel (`OsdRole.panel`) on sampled glass. Panels
  /// draw the accent and status tones as text, so it keeps a heavier base
  /// than [modalTintOpacity]; set by the same sweep.
  static const double osdPanelTintOpacity = 0.35;

  /// Spacing of the adaptive tint's luma grid on OSD glass: 0.1.0's 12 pt,
  /// wider than the kit's [adaptiveRadius], so a bright patch near an OSD
  /// glyph raises the tint as it did before the kit was retuned.
  static const double osdAdaptiveRadius = 12.0;
}
