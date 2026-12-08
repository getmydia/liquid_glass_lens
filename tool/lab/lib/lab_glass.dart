import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_lens/liquid_glass_lens.dart';

import 'lab_env.dart';

/// A Liquid Glass sample: [LiquidGlassFilter] clipped to [radius], tinted
/// with [base] at [opacity].
Widget labGlass(
  double radius,
  Color base,
  double opacity, {
  double? adaptiveMax,
  LiquidGlassProfile profile = LiquidGlassProfile.lens,
  double adaptiveRadius = GlassTokens.adaptiveRadius,
  Widget child = const SizedBox.expand(),
}) => ClipRRect(
  borderRadius: BorderRadius.circular(radius),
  child: LiquidGlassFilter(
    radius: radius,
    tint: base.withValues(alpha: opacity),
    adaptiveTintMax: adaptiveMax,
    profile: profile,
    adaptiveRadius: adaptiveRadius,
    child: child,
  ),
);

/// An icon and a label in [labInk], centred, as on the Play button.
Widget labLabel(IconData icon, String text, {double fontSize = 16}) => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Icon(icon, color: labInk, size: 22),
    const SizedBox(width: 4),
    Text(
      text,
      style: TextStyle(
        color: labInk,
        fontWeight: FontWeight.w600,
        fontSize: fontSize,
      ),
    ),
  ],
);

/// A small caption naming a sample; nothing under `LAB_CLEAN`.
Widget labTag({
  required double top,
  required double left,
  required String text,
}) => labClean
    // Positioned, so the Stack still sizes from its constraints, not from
    // an empty child.
    ? Positioned(top: top, left: left, child: const SizedBox.shrink())
    : Positioned(
        top: top,
        left: left,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          color: Colors.black.withValues(alpha: 0.6),
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ),
      );

/// The lens profile with a light blur and a deep, strongly bent rim, so the
/// refraction reads in a still image: the README hero and the showcase
/// comparison panel. Not a kit role; the kit's controls keep
/// [LiquidGlassProfile.lens].
const LiquidGlassProfile labShowcaseProfile = LiquidGlassProfile(
  blurSigma: 4,
  depth: 0.7,
  distortion: 1.25,
  dispersion: 0.05,
  saturation: 1.2,
  brightness: 0.04,
  lumaTarget: 0,
  lumaMix: 0,
  specular: 0.85,
  rimWidth: 1.5,
  rimHairline: 0.3,
  sideLight: 0.4,
  bottomLight: 0.6,
  innerGlow: 0.12,
  volumeSide: 0,
  volumeEnds: 0,
  interactive: false,
  shadow: [
    BoxShadow(color: Color(0x40000000), blurRadius: 30, offset: Offset(0, 12)),
  ],
);
