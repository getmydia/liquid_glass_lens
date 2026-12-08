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
    this.rimDiagonal = 0,
    this.rimFalloff = 0,
  });

  /// Small UI in the kit: buttons, chips, badges and pills. Lighter than the
  /// kit's blur (6, sigma 3): on the iPhone capture, backdrop text stays
  /// readable through a disabled button, so the blur is sigma 1.5 with no
  /// colour boost and a gentle bend. It skips the kit's side and volume
  /// light and its hairline, which drew a white outline around every button:
  /// the rim is a soft glow along the top and bottom that fades inward.
  /// Tuned against the iPhone capture in `tool/compare_native` (the lab's
  /// `kit_phone` scene sets the two side by side).
  static const LiquidGlassProfile lens = LiquidGlassProfile(
    blurSigma: 1.5,
    depth: 0.4,
    distortion: 0.45,
    dispersion: 0,
    saturation: 1.05,
    brightness: 0.04,
    lumaTarget: 0,
    lumaMix: 0,
    specular: 0.45,
    rimWidth: 1.25,
    rimHairline: 0,
    sideLight: 0,
    bottomLight: 0.8,
    innerGlow: 0.04,
    volumeSide: 0,
    volumeEnds: 0,
    interactive: true,
    rimDiagonal: 1,
    rimFalloff: 1,
    shadow: [
      BoxShadow(color: Color(0x0A000000), blurRadius: 15, offset: Offset(0, 8)),
      BoxShadow(color: Color(0x1F000000), blurRadius: 1.5, spreadRadius: 0.25),
    ],
  );

  /// Large UI in the kit: dialogs, sheets, popovers, menus, cards
  /// and floating side panes. Reference: blur 30, saturation 1.2, distortion 0.3,
  /// depth 0.9, a grey 25 luminosity wash, shadow 0 18 48 at 45%. The blur,
  /// saturation and wash are read from the iPhone capture instead, where an
  /// alert keeps the colour of what is behind it and lifts black to a grey:
  /// the kit's darker wash plus our role tint read as a smoked slab. Its
  /// rim is a faint glow along the top and bottom with no hairline, as the
  /// capture shows no drawn border.
  static const LiquidGlassProfile panel = LiquidGlassProfile(
    blurSigma: 4,
    depth: 0.9,
    distortion: 0.35,
    dispersion: 0,
    saturation: 1.1,
    brightness: 0,
    lumaTarget: 0.24,
    lumaMix: 0.55,
    specular: 0.22,
    rimWidth: 5.0,
    rimHairline: 0,
    sideLight: 0.1,
    bottomLight: 0.5,
    innerGlow: 0.04,
    volumeSide: 0,
    volumeEnds: 0.03,
    interactive: false,
    shadow: [
      BoxShadow(
        color: Color(0x73000000),
        blurRadius: 48,
        offset: Offset(0, 18),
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

  /// How far the rim light turns from top and bottom (0, the default) to a
  /// diagonal (1): a key light from the upper left with [bottomLight] on the
  /// lower right, as iOS lights its glass controls.
  final double rimDiagonal;

  /// The rim's falloff inward: 0 (the default) is a squared smoothstep over
  /// 1.5 x [rimWidth]; 1 is a Gaussian of width [rimWidth], a softer glow
  /// with no inner boundary.
  final double rimFalloff;

  /// Light lifted toward the left and right of the interior.
  final double volumeSide;

  /// Light taken from the interior near the top and bottom.
  final double volumeEnds;

  /// Whether hover and press boost the rim and add a press glow.
  final bool interactive;

  /// Drop shadow under the surface.
  final List<BoxShadow> shadow;
}
