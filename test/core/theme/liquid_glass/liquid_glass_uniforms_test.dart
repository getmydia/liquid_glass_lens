import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_uniforms.dart';

void main() {
  test('packs uniforms in shader order, scaled to physical pixels', () {
    const tint = Color(0x80102030);
    const p = LiquidGlassProfile.lens;
    const u = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 20,
      tint: tint,
      light: Offset(0.5, 1),
      specularBoost: 0.1,
    );
    final band = LiquidGlassUniforms.edgeBandFor(p, 20, const Size(100, 40));
    expect(band, p.depth * 20);
    expect(u.toFloats(const Size(100, 40)).sublist(0, 16), [
      200, 80, // uSurface
      40, // uRadius
      band * 2, // uEdge
      p.distortion * band * 2, // uRefraction
      p.dispersion,
      p.saturation,
      p.brightness,
      p.specular + 0.1,
      p.rimWidth * 2,
      0.5, 1, // uLight
      tint.r, tint.g, tint.b, tint.a,
    ]);
  });

  test('edge band is capped at half the short side', () {
    expect(
      LiquidGlassUniforms.edgeBandFor(
        LiquidGlassProfile.panel,
        1000,
        const Size(300, 40),
      ),
      20,
    );
  });

  test('appends the kit lighting terms after the existing uniforms', () {
    const p = LiquidGlassProfile.panel;
    const u = LiquidGlassUniforms(
      devicePixelRatio: 1,
      radius: 34,
      tint: Color(0x80000000),
      profile: p,
    );
    final floats = u.toFloats(const Size(300, 200));
    expect(floats.sublist(25), [
      p.sideLight,
      p.volumeSide,
      p.volumeEnds,
      p.lumaTarget,
      p.lumaMix,
      p.lumaPull,
      p.rimFalloff,
      p.sideShade,
      p.frostTarget,
      p.frostMix,
      p.frostChroma,
      p.innerGlowWidth,
      p.rimExponent,
      p.lightDimTop,
      p.lightDimBottom,
      p.frostCurve,
      p.frostChroma, // frostChromaLight unset: the chroma is constant
      p.dome,
      p.bottomShade,
      p.bottomShadeWidth,
      p.lensExponent,
      0, // single pass
      p.sharpWeight,
      1, // zoom
      0,
    ]);
  });

  test('appends glow, adaptive, press and rim uniforms after the tint', () {
    const tint = Color(0x80102030);
    const p = LiquidGlassProfile.lens;
    const u = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 20,
      tint: tint,
      adaptiveMax: 0.7,
      glow: 0.3,
    );
    final floats = u.toFloats(const Size(100, 40));
    expect(floats, hasLength(50));
    expect(floats.sublist(16, 25), [
      p.innerGlow,
      0.7,
      GlassTokens.adaptiveLumaLow,
      GlassTokens.adaptiveLumaHigh,
      0.3,
      GlassTokens.pressGlowRadius,
      GlassTokens.adaptiveRadius * 2, // uAdaptRadius
      p.rimHairline,
      p.bottomLight,
    ]);
  });

  test('a null adaptiveMax keeps the tint alpha fixed', () {
    const tint = Color(0x80102030);
    const u = LiquidGlassUniforms(devicePixelRatio: 1, radius: 8, tint: tint);
    final floats = u.toFloats(const Size(10, 10));
    expect(floats[17], tint.a);
    expect(floats[20], 0);
  });

  test('equality covers adaptiveMax and glow', () {
    const base = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
    );
    const same = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
    );
    const adapt = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
      adaptiveMax: 0.5,
    );
    const glow = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
      glow: 0.2,
    );
    expect(base, same);
    expect(base.hashCode, same.hashCode);
    expect(base, isNot(adapt));
    expect(base, isNot(glow));
    expect(adapt.hashCode, isNot(base.hashCode));
    expect(glow.hashCode, isNot(base.hashCode));
  });

  test('a custom adaptive ramp is written and compared', () {
    const base = LiquidGlassUniforms(
      devicePixelRatio: 1,
      radius: 8,
      tint: Color(0xFF000000),
      adaptiveMax: 0.85,
    );
    const ramp = LiquidGlassUniforms(
      devicePixelRatio: 1,
      radius: 8,
      tint: Color(0xFF000000),
      adaptiveMax: 0.85,
      adaptiveLumaLow: 0.25,
      adaptiveLumaHigh: 1.0,
    );
    final floats = ramp.toFloats(const Size(10, 10));
    expect(floats.sublist(18, 20), [0.25, 1.0]);
    expect(base, isNot(ramp));
    expect(base.hashCode, isNot(ramp.hashCode));
  });

  test('writes after the engine-owned uSize', () {
    expect(LiquidGlassUniforms.firstIndex, 2);
  });

  test('value equality drives repaint decisions', () {
    const a = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
    );
    const b = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
    );
    const c = LiquidGlassUniforms(
      devicePixelRatio: 3,
      radius: 8,
      tint: Color(0xFF000000),
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
  });

  test('the panel profile refracts but is not interactive', () {
    const p = LiquidGlassProfile.panel;
    const u = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 20,
      tint: Color(0x80102030),
      profile: p,
    );
    final f = u.toFloats(const Size(100, 40));
    expect(f, hasLength(50));
    expect(p.distortion, greaterThan(0));
    expect(p.interactive, isFalse);
    expect(f[4], greaterThan(0)); // uRefraction
    expect(f[6], p.saturation);
    expect(f[7], p.brightness);
    expect(f[8], p.specular);
    expect(f[16], p.innerGlow);
    expect(f[23], p.rimHairline);
    expect(f[24], p.bottomLight);
  });

  test(
    'the kit frosts and lights its edges as the native captures measure',
    () {
      for (final p in [LiquidGlassProfile.lens, LiquidGlassProfile.panel]) {
        // Frost, not darkening: the backdrop's luminance is pulled toward a
        // grey and its chroma kept, so dark content lifts and bright dims.
        expect(p.frostMix, greaterThan(0));
        expect(p.lumaMix, 0);
        // A thin line at the top and bottom edges, an inner glow that fades
        // from them, and unlit sides with a dark hairline: no outline.
        expect(p.rimFalloff, 1);
        expect(p.rimWidth, lessThan(1));
        expect(p.sideLight, 0);
        expect(p.rimHairline, 0);
        expect(p.innerGlow, greaterThan(0));
      }
      // The panel keeps its dark side hairline; native controls measure a
      // faint light one instead.
      expect(LiquidGlassProfile.panel.sideShade, greaterThan(0));
      expect(LiquidGlassProfile.lens.sideShade, lessThan(0));
      // Controls keep the backdrop almost sharp; panels blur it a little.
      expect(LiquidGlassProfile.lens.blurSigma, lessThan(1));
      expect(LiquidGlassProfile.panel.blurSigma, lessThan(3));
    },
  );

  test('the thumbs and the OSD keep their own rim and no frost', () {
    for (final p in [
      LiquidGlassProfile.clear,
      LiquidGlassProfile.osdPill,
      LiquidGlassProfile.osdPanel,
    ]) {
      expect(p.rimFalloff, 0);
      expect(p.sideShade, 0);
      expect(p.frostMix, 0);
      expect(p.innerGlowWidth, 0);
      expect(p.frostCurve, 0);
      expect(p.rimExponent, 2);
      expect(p.lightDimTop, 0);
      expect(p.lightDimBottom, 0);
      expect(p.dome, 0);
      expect(p.bottomShade, 0);
    }
  });

  test('the lens writes its measured frost and edge terms', () {
    const p = LiquidGlassProfile.lens;
    const u = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 24,
      tint: Color(0x00000000),
      profile: p,
    );
    final f = u.toFloats(const Size(48, 48));
    expect(f.sublist(36), [
      p.innerGlowWidth * 2,
      p.rimExponent,
      p.lightDimTop,
      p.lightDimBottom,
      p.frostCurve,
      p.frostChromaLight,
      p.dome,
      p.bottomShade,
      p.bottomShadeWidth * 2,
      p.lensExponent,
      0,
      p.sharpWeight,
      1, // zoom
      0,
    ]);
    // Native iPhone glass bends the backdrop 0.68 of the corner radius
    // inward at the rim, (1 - t)^2.55 across 0.543 of it.
    expect(p.depth, 0.543);
    expect(p.distortion * p.depth, closeTo(0.68, 0.005));
    expect(p.lensExponent, 2.55);
    // and keeps 0.305 of the bent backdrop's detail: two passes.
    expect(p.twoPass, isTrue);
    expect(u.toFloats(const Size(48, 48), pass: 1).sublist(46, 48), [
      1,
      p.sharpWeight,
    ]);
    expect(u.toFloats(const Size(48, 48), pass: 2).sublist(46, 48), [2, 0]);
    // Native glass maps black to 32 and white to 183 (8-bit sRGB).
    double grey(double v) =>
        v + p.frostMix * (p.frostTarget - v) + p.frostCurve * v * (1 - v);
    expect(grey(0) * 255, closeTo(31.6, 0.5));
    expect(grey(1) * 255, closeTo(182.7, 0.5));
    // Its shadow is cast outside the glass only.
    expect(p.shadowUnderGlass, isFalse);
  });

  test('zoom is written and compared', () {
    const a = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 12,
      tint: Color(0x00000000),
    );
    const b = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 12,
      tint: Color(0x00000000),
      zoom: 1.4,
    );
    expect(b.toFloats(const Size(37, 24))[48], 1.4);
    expect(a == b, isFalse);
  });

  test('the OSD profiles keep 0.1.0 and its two-way panel wash', () {
    const pill = LiquidGlassProfile.osdPill;
    const panel = LiquidGlassProfile.osdPanel;
    expect(pill.blurSigma, 20);
    expect(pill.brightness, 0.07);
    expect(pill.specular, 0.85);
    expect(panel.blurSigma, 15);
    expect(panel.lumaTarget, 0.1);
    expect(panel.lumaMix, 0.3);
    expect(panel.lumaPull, 1);
    expect(LiquidGlassProfile.panel.lumaPull, 0);
  });

  test('a custom adaptive radius is written and compared', () {
    const base = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
    );
    const wide = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
      adaptiveRadius: 12,
    );
    expect(wide.toFloats(const Size(10, 10))[22], 24);
    expect(base, isNot(wide));
    expect(base.hashCode, isNot(wide.hashCode));
  });

  test('the panel has no outline either', () {
    const p = LiquidGlassProfile.panel;
    expect(p.rimHairline, 0);
    expect(p.sideLight, lessThanOrEqualTo(0.1));
  });

  test('the lens profile is the default', () {
    const u = LiquidGlassUniforms(
      devicePixelRatio: 1,
      radius: 8,
      tint: Color(0xFF000000),
    );
    expect(u.profile, same(LiquidGlassProfile.lens));
  });

  test('equality covers the profile', () {
    const lens = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
    );
    const panel = LiquidGlassUniforms(
      devicePixelRatio: 2,
      radius: 8,
      tint: Color(0xFF000000),
      profile: LiquidGlassProfile.panel,
    );
    expect(lens, isNot(panel));
    expect(lens.hashCode, isNot(panel.hashCode));
  });
}
