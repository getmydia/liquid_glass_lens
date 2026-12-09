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
    this.frostCurve = 0,
    this.frostChromaLight,
    this.rimExponent = 2,
    this.lightDimTop = 0,
    this.lightDimBottom = 0,
    this.dome = 0,
    this.bottomShade = 0,
    this.bottomShadeWidth = 1,
    this.lensExponent = 3,
    this.sharpWeight = 1,
    this.wideSigma = 0,
    this.shadowUnderGlass = true,
  });

  /// Small UI in the kit: buttons, chips, badges and pills. Fitted by least
  /// squares to SwiftUI's `.glass` buttons on macOS 26 over 54 flat grounds
  /// (`tool/compare_native`'s calibration scene: 24 greys and 30 colours),
  /// 0.8 of a level rms over 84,000 pixels of the greys. The fill is the
  /// frost alone: luminance 32 over black, 183 over white, on a curve that
  /// bows up, and chroma boosted over dark content and kept over light. A
  /// line of light about half a point wide on the top and bottom with a glow
  /// that fades over two points, both weaker over light content, a slight
  /// darkening toward the rim and inside the bottom edge over light content,
  /// the rim's bend measured on an iPhone, 30.5% of the backdrop's detail
  /// kept and the rest averaged across the glass,
  /// and a tight shadow cast only outside the glass. No tint.
  static const LiquidGlassProfile lens = LiquidGlassProfile(
    blurSigma: 0.75,
    depth: 0.543,
    distortion: 1.252,
    lensExponent: 2.55,
    sharpWeight: 0.305,
    wideSigma: 40,
    dispersion: 0,
    saturation: 1.0,
    brightness: 0,
    lumaTarget: 0,
    lumaMix: 0,
    specular: 0.411,
    rimWidth: 0.542,
    rimHairline: 0,
    sideLight: 0,
    bottomLight: 1.286,
    innerGlow: 0.0563,
    innerGlowWidth: 1.832,
    volumeSide: 0,
    volumeEnds: 0,
    interactive: true,
    rimFalloff: 1,
    rimExponent: 2.754,
    lightDimTop: 0.152,
    lightDimBottom: 0.522,
    dome: 0.0186,
    bottomShade: 0.0483,
    bottomShadeWidth: 2.541,
    sideShade: -0.0501,
    frostTarget: 0.3056,
    frostMix: 0.4061,
    frostCurve: 0.3569,
    frostChroma: 1.198,
    frostChromaLight: 0.877,
    shadow: [
      BoxShadow(
        color: Color.from(alpha: 0.014, red: 0, green: 0, blue: 0),
        blurRadius: 3.9,
        offset: Offset(0, 6),
      ),
    ],
    shadowUnderGlass: false,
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
  /// iOS draws the ends of its glass controls (0, the default, draws none;
  /// negative lights them).
  final double sideShade;

  /// Frost: the backdrop's luminance is pulled toward [frostTarget] by
  /// [frostMix], bowed up by [frostCurve] (`curve * l * (1 - l)`, zero at
  /// black and white), and its chroma scaled by [frostChroma] over black,
  /// moving to [frostChromaLight] over white. A milky layer rather than a
  /// blur: dark content lifts, bright content dims, and colour mostly
  /// survives. [frostMix] 0 (the default) skips it.
  final double frostTarget;
  final double frostMix;
  final double frostChroma;
  final double frostCurve;

  /// Chroma kept by the frost over white; null (the default) is
  /// [frostChroma] at every luminance.
  final double? frostChromaLight;

  /// The top and bottom light falls off around the shape as `(-n.y)` to
  /// this power, n the outward normal (2, the default).
  final double rimExponent;

  /// Share of the top and of the bottom light (rim and inner glow) lost per
  /// unit of the body's luma: native glass lights its edges less over light
  /// content (0, the default, keeps it constant).
  final double lightDimTop;
  final double lightDimBottom;

  /// Darkening toward the rim over light content: `dome * luma * d^2`, d
  /// running from 0 on the short side's centre line to 1 at the rim.
  final double dome;

  /// A dark band inside the bottom edge over light content, times the
  /// body's luma, fading inward with an e-fold of [bottomShadeWidth] logical
  /// pixels.
  final double bottomShade;
  final double bottomShadeWidth;

  /// How the refraction falls off across the edge band: the bend is
  /// `(1 - t)^lensExponent` of its full amount, t running from 0 at the rim
  /// to 1 at the band's inner edge.
  final double lensExponent;

  /// The share of the bent backdrop's detail the glass keeps. Below 1 the
  /// rest is the backdrop averaged wide, Gaussian [wideSigma] logical pixels,
  /// in a second backdrop pass. 1 (the default) is a single pass.
  final double sharpWeight;
  final double wideSigma;

  /// Whether [sharpWeight] calls for the second, wide pass.
  bool get twoPass => sharpWeight < 1 && wideSigma > 0;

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

  /// Whether [shadow] is also painted under the glass, where the glass
  /// samples it: true (the default) darkens the backdrop it frosts by the
  /// shadow's alpha. The [lens] was measured without it, so it paints its
  /// shadow only outside the shape.
  final bool shadowUnderGlass;
}
