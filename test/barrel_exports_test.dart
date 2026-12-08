import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/liquid_glass_lens.dart';

void main() {
  test('LiquidGeometry is reachable through the barrel', () {
    expect(LiquidGeometry.minHitTarget, 44);
    expect(LiquidGeometry.tabBarHeight, 62);
  });

  test('liquidAdaptiveAlpha is reachable through the barrel', () {
    double alpha(double luma) =>
        liquidAdaptiveAlpha(base: 0.2, max: 0.6, backdropLuma: luma);
    expect(alpha(0), closeTo(0.2, 1e-9));
    expect(alpha(1), closeTo(0.6, 1e-9));
    expect(alpha(0.5), inInclusiveRange(0.2, 0.6));
  });
}
