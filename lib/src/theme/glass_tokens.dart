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
  /// Panels also draw the status tones: `warningText` needs 4.5:1 and the
  /// `error` icon 3:1, and no backdrop adapts, so the fixed tint must clear
  /// them. Smallest multiple of 0.05 that does: 0.80 leaves `warningText` at
  /// 4.25:1 and the `error` icon at 2.57:1, 0.85 gives 5.08:1 and 3.08:1.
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

  /// Opacity of `GlassSlider`'s white knob where there is no shader to
  /// refract with (dry glass, a missing shader program, Reduce Transparency).
  static const double knobFillOpacity = 0.85;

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
  static const double adaptiveRadius = 12.0;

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
  static const double modalTintOpacity = 0.35;
  static const double controlTintOpacity = 0.2;
  static const double chromeAdaptiveMax = 0.9;
  static const double modalAdaptiveMax = 0.85;
  static const double controlAdaptiveMax = 0.65;

  /// The toolbar's scroll edge band: a plain blur under a ground gradient,
  /// opaque enough for the title at the top, clearer where the chips sit.
  static const double scrollEdgeBlurSigma = 20.0;
  static const double scrollEdgeTopOpacity = 0.8;
  static const double scrollEdgeBottomOpacity = 0.35;

  /// The prominent button's white tint (the design system's primary pill).
  static const double prominentTintOpacity = 0.85;

  /// Added to the tint opacity when Increase Contrast is on.
  static const double highContrastTintBoost = 0.15;

  /// Rim alpha drawn as a border when Increase Contrast is on.
  static const double highContrastRimAlpha = 0.6;

  /// Press feedback: scale, drag stretch, and timing.
  static const double pressScale = 1.04;
  static const double pressStretch = 2.0;
  static const Duration pressDuration = Duration(milliseconds: 180);

  /// Easing for the press swell: a slight overshoot before it settles.
  static const Curve pressCurve = Curves.easeOutBack;

  /// Diameter of a floating glass icon button: 44, Apple's minimum touch
  /// target.
  static const double iconButtonSize = 44.0;

  /// Clearance kept above and below a glass icon button in a short row.
  static const double iconButtonInset = 4.0;

  /// Minimum width of a glass dialog, matching Material's AlertDialog.
  static const double dialogMinWidth = 280.0;

  // ---------------------------------------------------------------------------
  // Frosted fallback
  //
  // What a tinted `GlassSurface` paints off Liquid Glass, or where the shader
  // is unavailable: a plain backdrop blur under a translucent fill.
  // ---------------------------------------------------------------------------

  /// Blur behind chrome, sidebar and control surfaces (Mydia
  /// `DepthTokens.blurChrome`).
  static const double chromeBlurSigma = 10.0;

  /// Blur behind modal surfaces: popovers, sheets, dialogs (Mydia
  /// `DepthTokens.blurModal`).
  static const double modalBlurSigma = 8.0;

  /// Blur behind the media-card hover overlay (Mydia
  /// `DepthTokens.blurHoverOverlay`).
  static const double hoverOverlayBlurSigma = 2.0;

  /// Fill opacity of chrome surfaces (Mydia `DepthTokens.chromeFillOpacity`).
  static const double chromeFillOpacity = 0.8;

  /// Fill opacity of modal surfaces (Mydia `DepthTokens.modalFillOpacity`).
  static const double modalFillOpacity = 0.6;

  /// Alpha of the theme border drawn around a modal surface (the literal in
  /// Mydia's `GlassSurface.modal`).
  static const double modalBorderAlpha = 0.2;

  /// A faint white edge highlight: the faux surface's rim (Mydia
  /// `DepthTokens.rimColor`).
  static const Color rimColor = Color(0x14FFFFFF); // white @ ~0.08

  /// Rim and hairline width (Mydia `DepthTokens.rimWidth`).
  static const double rimWidth = 1.0;

  // ---------------------------------------------------------------------------
  // OSD
  // ---------------------------------------------------------------------------

  /// The tint of an OSD-role surface (`GlassSurface.osdRole`) on sampled and
  /// dry glass: a warm near-black, fixed because the OSD sits over video, not
  /// the app ground (Mydia `DepthTokens.osdTint`).
  static const Color osdTint = Color(0xFF0C0B0A);
}
