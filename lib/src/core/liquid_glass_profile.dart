import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The shader values that differ between Liquid Glass materials.
///
/// [lens] is the floating control layer: a light blur, a bent rim, and a
/// specular rim lit from above and below, nearly clear like Apple's glass
/// controls. Large surfaces take [panel], the kit's Large UI: a heavier blur
/// and a luminosity wash with a discreet edge.
/// [clear] is the kit's clear glass for slider and segmented thumbs. Tint and
/// adaptive tint stay per surface.
@immutable
class LiquidGlassProfile {
  const LiquidGlassProfile({
    required this.blurSigma,
    required this.depth,
    required this.distortion,
    required this.dispersion,
    required this.saturation,
    required this.brightness,
    required this.lumaTarget,
    required this.lumaMix,
    required this.specular,
    required this.rimWidth,
    required this.rimHairline,
    required this.sideLight,
    required this.bottomLight,
    required this.innerGlow,
    required this.volumeSide,
    required this.volumeEnds,
    required this.interactive,
    required this.shadow,
    this.lumaPull = 0,
    this.rimFalloff = 0,
    this.sideShade = 0,
    this.frostTarget = 0,
    this.frostMix = 0,
    this.frostChroma = 1,
    this.innerGlowWidth = 0,
  });

  /// Small UI in the kit: buttons, chips, badges and pills. Fitted to pixel
  /// measurements of SwiftUI's glass buttons on an iPhone: a frost (the
  /// backdrop's luminance pulled toward 0.58 by 0.45, 86% of its chroma
  /// kept) over a blur under a point, a thin line at the top and bottom with
  /// a glow that fades inward over a few points, and a dark hairline on the
  /// sides. No tint: the frost is the fill.
  /// Tuned against the iPhone capture in `tool/compare_native` (the lab's
  /// `kit_phone` scene sets the two side by side).
  static const LiquidGlassProfile lens = LiquidGlassProfile(
    blurSigma: 0.75,
    depth: 0.4,
    distortion: 0.45,
    dispersion: 0,
    saturation: 1.0,
    brightness: 0,
    lumaTarget: 0,
    lumaMix: 0,
    specular: 0.08,
    rimWidth: 0.6,
    rimHairline: 0,
    sideLight: 0,
    bottomLight: 1.1,
    innerGlow: 0.08,
    volumeSide: 0,
    volumeEnds: 0,
    interactive: true,
    rimFalloff: 1,
    sideShade: 0.3,
    frostTarget: 0.58,
    frostMix: 0.45,
    frostChroma: 0.86,
    shadow: [
      BoxShadow(color: Color(0x0A000000), blurRadius: 15, offset: Offset(0, 8)),
    ],
  );

  /// Large UI in the kit: dialogs, sheets, popovers, menus, cards and
  /// floating side panes. Fitted to an alert and a menu on the iPhone
  /// capture, like [lens]: a darker, more saturated frost (toward 0.38 by
  /// 0.35, chroma 1.1) over a blur of sigma 2.5, the same top and bottom
  /// line with a longer glow, a faint dark hairline on the sides and a
  /// light shadow.
  static const LiquidGlassProfile panel = LiquidGlassProfile(
    blurSigma: 2.5,
    depth: 0.9,
    distortion: 0.35,
    dispersion: 0,
    saturation: 1.0,
    brightness: 0,
    lumaTarget: 0,
    lumaMix: 0,
    specular: 0.28,
    rimWidth: 0.6,
    rimHairline: 0,
    sideLight: 0,
    bottomLight: 0.7,
    innerGlow: 0.08,
    innerGlowWidth: 3.5,
    volumeSide: 0,
    volumeEnds: 0,
    interactive: false,
    rimFalloff: 1,
    sideShade: 0.15,
    frostTarget: 0.38,
    frostMix: 0.35,
    frostChroma: 1.1,
    shadow: [
      BoxShadow(
        color: Color(0x24000000),
        blurRadius: 30,
        offset: Offset(0, 10),
      ),
    ],
  );

  /// Video player chrome pills (`OsdRole.pill`): 0.1.0's lens, kept so the
  /// OSD's legibility and look do not move when the kit's controls are
  /// retuned. Its labels are translucent whites over moving video, which the
  /// kit's clearer lens was not rated for.
  static const LiquidGlassProfile osdPill = LiquidGlassProfile(
    blurSigma: 20,
    depth: 0.4,
    distortion: 1.25,
    dispersion: 0.05,
    saturation: 1.3,
    brightness: 0.07,
    lumaTarget: 0,
    lumaMix: 0,
    specular: 0.85,
    rimWidth: 1.5,
    rimHairline: 0.12,
    sideLight: 0,
    bottomLight: 0.6,
    innerGlow: 0.12,
    volumeSide: 0,
    volumeEnds: 0,
    interactive: true,
    shadow: [
      BoxShadow(color: Color(0x0A000000), blurRadius: 15, offset: Offset(0, 8)),
    ],
  );

  /// Video player chrome panels (`OsdRole.panel`): 0.1.0's panel, with its
  /// two-way luminosity wash ([lumaPull] 1), kept for the same reason as
  /// [osdPill]: the OSD draws status tones and translucent whites the kit's
  /// clearer panel was not rated for.
  static const LiquidGlassProfile osdPanel = LiquidGlassProfile(
    blurSigma: 15,
    depth: 0.9,
    distortion: 0.3,
    dispersion: 0,
    saturation: 1.2,
    brightness: 0,
    lumaTarget: 0.1,
    lumaMix: 0.3,
    lumaPull: 1,
    specular: 0.45,
    rimWidth: 1.0,
    rimHairline: 0.4,
    sideLight: 0.4,
    bottomLight: 0.3,
    innerGlow: 0,
    volumeSide: 0,
    volumeEnds: 0.08,
    interactive: false,
    shadow: [
      BoxShadow(
        color: Color(0x73000000),
        blurRadius: 48,
        offset: Offset(0, 18),
      ),
    ],
  );

  /// Clear glass in the kit: slider and segmented thumbs. No blur,
  /// distortion 0.08, depth 0.4. The shadow is not from the kit; it keeps the
  /// knob visible over a flat track.
  static const LiquidGlassProfile clear = LiquidGlassProfile(
    blurSigma: 0,
    depth: 0.4,
    distortion: 0.08,
    dispersion: 0,
    saturation: 1.0,
    brightness: 0.02,
    lumaTarget: 0,
    lumaMix: 0,
    specular: 0.85,
    rimWidth: 1.0,
    rimHairline: 0.5,
    sideLight: 0.6,
    bottomLight: 0.6,
    innerGlow: 0,
    volumeSide: 0,
    volumeEnds: 0,
    interactive: true,
    shadow: [
      BoxShadow(color: Color(0x26000000), blurRadius: 8, offset: Offset(0, 2)),
    ],
  );

  /// Gaussian blur under the shader.
  final double blurSigma;

  /// Edge band as a fraction of the corner radius (the kit's depth).
  final double depth;

  /// Rim displacement as a fraction of the edge band (the kit's distortion).
  final double distortion;

  /// Extra displacement of red over blue, as a fraction of the displacement.
  final double dispersion;

  final double saturation;
  final double brightness;

  /// Luminance the backdrop is pulled toward, and how far (the kit's
  /// luminosity wash; hue survives).
  final double lumaTarget;
  final double lumaMix;

  /// How much of [lumaMix] also pulls luminance above [lumaTarget] down
  /// toward it: 0 (the default) only lifts dark backdrop, 1 is a two-way
  /// wash, as 0.1.0's panel was.
  final double lumaPull;

  /// Specular rim intensity at rest.
  final double specular;
  final double rimWidth;

  /// Rim light on every edge, as a fraction of [specular].
  final double rimHairline;

  /// Rim light on the left and right edges, relative to the top.
  final double sideLight;

  /// The bottom edge's highlight relative to the top edge's.
  final double bottomLight;

  /// Light across the edge band on the top and bottom edges.
  final double innerGlow;

  /// The rim's falloff inward: 0 (the default) is a squared smoothstep over
  /// 1.5 x [rimWidth]; 1 is a Gaussian of width [rimWidth], a thin line with
  /// no inner boundary.
  final double rimFalloff;

  /// A dark hairline on the left and right edges, of width [rimWidth], as
  /// iOS draws the ends of its glass controls (0, the default, draws none).
  final double sideShade;

  /// Frost: the backdrop's luminance is pulled toward [frostTarget] by
  /// [frostMix] and its chroma scaled by [frostChroma]. A milky layer
  /// rather than a blur: dark content lifts, bright content dims, and
  /// colour mostly survives. [frostMix] 0 (the default) skips it.
  final double frostTarget;
  final double frostMix;
  final double frostChroma;

  /// The [innerGlow]'s falloff inward: an exponential with this e-fold, in
  /// logical pixels. 0 (the default) fades it cubically across the edge band
  /// instead, which on a panel's deep band stays bright too far in.
  final double innerGlowWidth;

  /// Light lifted toward the left and right of the interior.
  final double volumeSide;

  /// Light taken from the interior near the top and bottom.
  final double volumeEnds;

  /// Whether hover and press boost the rim and add a press glow.
  final bool interactive;

  /// Drop shadow under the surface.
  final List<BoxShadow> shadow;
}
