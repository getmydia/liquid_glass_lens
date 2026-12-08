import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_adaptive.dart';

void main() {
  group('liquidAdaptiveAlpha', () {
    test('dark backdrop keeps the base alpha', () {
      expect(liquidAdaptiveAlpha(base: 0.3, max: 0.65, backdropLuma: 0.0), 0.3);
    });
    test('bright backdrop reaches the max', () {
      expect(
        liquidAdaptiveAlpha(base: 0.3, max: 0.65, backdropLuma: 1.0),
        closeTo(0.65, 1e-9),
      );
    });
    test('midpoint follows smoothstep', () {
      final mid =
          (GlassTokens.adaptiveLumaLow + GlassTokens.adaptiveLumaHigh) / 2;
      expect(
        liquidAdaptiveAlpha(base: 0.2, max: 0.6, backdropLuma: mid),
        closeTo(0.4, 1e-9),
      );
    });
    test('a custom ramp moves where the tint starts and saturates', () {
      expect(
        liquidAdaptiveAlpha(
          base: 0.05,
          max: 0.85,
          backdropLuma: 0.25,
          lo: 0.25,
          hi: 1.0,
        ),
        0.05,
      );
      expect(
        liquidAdaptiveAlpha(
          base: 0.05,
          max: 0.85,
          backdropLuma: 0.625,
          lo: 0.25,
          hi: 1.0,
        ),
        closeTo(0.45, 1e-9),
      );
    });
    test('a max below the base never lowers it', () {
      expect(
        liquidAdaptiveAlpha(base: 0.85, max: 0.5, backdropLuma: 1.0),
        0.85,
      );
    });
  });
}
