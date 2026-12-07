import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';

void main() {
  test('GlassTokens holds the values pinned at Mydia 3c5740959', () {
    expect(GlassTokens.dryTintOpacity, 0.70);
    expect(GlassTokens.dryPanelTintOpacity, 0.85);
    expect(GlassTokens.dryCatchLightAlpha, 0.06);
    expect(GlassTokens.dryPressGlow, 0.03);
    expect(GlassTokens.knobFillOpacity, 0.85);
    expect(GlassTokens.hoverSpecularBoost, 0.2);
    expect(GlassTokens.pressSpecularBoost, 0.35);
    expect(GlassTokens.adaptiveLumaLow, 0.15);
    expect(GlassTokens.adaptiveLumaHigh, 0.9);
    expect(GlassTokens.adaptiveRadius, 12.0);
    expect(GlassTokens.pressGlow, 0.18);
    expect(GlassTokens.pressGlowRadius, 0.9);
    expect(GlassTokens.lightRest, const Offset(0.25, 0.0));
    expect(GlassTokens.chromeTintOpacity, 0.3);
    expect(GlassTokens.modalTintOpacity, 0.35);
    expect(GlassTokens.controlTintOpacity, 0.2);
    expect(GlassTokens.chromeAdaptiveMax, 0.9);
    expect(GlassTokens.modalAdaptiveMax, 0.85);
    expect(GlassTokens.controlAdaptiveMax, 0.65);
    expect(GlassTokens.scrollEdgeBlurSigma, 20.0);
    expect(GlassTokens.scrollEdgeTopOpacity, 0.8);
    expect(GlassTokens.scrollEdgeBottomOpacity, 0.35);
    expect(GlassTokens.prominentTintOpacity, 0.85);
    expect(GlassTokens.highContrastTintBoost, 0.15);
    expect(GlassTokens.highContrastRimAlpha, 0.6);
    expect(GlassTokens.pressScale, 1.04);
    expect(GlassTokens.pressStretch, 2.0);
    expect(GlassTokens.pressDuration, const Duration(milliseconds: 180));
    expect(GlassTokens.pressCurve, Curves.easeOutBack);
    expect(GlassTokens.iconButtonSize, 44.0);
    expect(GlassTokens.iconButtonInset, 4.0);
    expect(GlassTokens.dialogMinWidth, 280.0);
    expect(GlassTokens.chromeBlurSigma, 10.0);
    expect(GlassTokens.modalBlurSigma, 8.0);
    expect(GlassTokens.hoverOverlayBlurSigma, 2.0);
    expect(GlassTokens.chromeFillOpacity, 0.8);
    expect(GlassTokens.modalFillOpacity, 0.6);
    expect(GlassTokens.modalBorderAlpha, 0.2);
    expect(GlassTokens.rimColor, const Color(0x14FFFFFF));
    expect(GlassTokens.rimWidth, 1.0);
    expect(GlassTokens.osdTint, const Color(0xFF0C0B0A));
  });
}
