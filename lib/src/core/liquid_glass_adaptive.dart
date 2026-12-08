import 'dart:math' as math;

import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';

/// The tint alpha the Liquid Glass shader uses at a pixel whose brightest
/// nearby backdrop luma is [backdropLuma] (0..1): [base] over dark content,
/// rising by smoothstep to [max] over bright content.
///
/// The ramp runs between [lo] and [hi], by default `GlassTokens.adaptiveLumaLow`
/// and `GlassTokens.adaptiveLumaHigh` (modal glass passes its own range). This mirrors the adaptive tint in
/// `liquid_glass.frag` exactly, so a contrast or legibility test can check
/// the shader's own maths without rendering. If [max] is below [base] the
/// result stays at [base].
double liquidAdaptiveAlpha({
  required double base,
  required double max,
  required double backdropLuma,
  double lo = GlassTokens.adaptiveLumaLow,
  double hi = GlassTokens.adaptiveLumaHigh,
}) {
  final t = ((backdropLuma - lo) / (hi - lo)).clamp(0.0, 1.0);
  final s = t * t * (3 - 2 * t);
  final ceiling = math.max(max, base);
  return base + (ceiling - base) * s;
}
