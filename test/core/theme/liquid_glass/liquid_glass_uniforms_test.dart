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
      p.rimDiagonal,
      p.rimFalloff,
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
    expect(floats, hasLength(33));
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
    expect(f, hasLength(33));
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

  test('the lens is clear glass with a soft rim glow, as iOS draws it', () {
    const p = LiquidGlassProfile.lens;
    // A light blur and no colour boost: backdrop text stays readable
    // through a disabled button, as on an iPhone.
    expect(p.blurSigma, 1.5);
    expect(p.saturation, 1.05);
    // Lit along a diagonal with a Gaussian falloff, as iOS lights its glass
    // controls: a thin edge that fades softly inward. Lit sides and a
    // hairline on every edge drew a white outline iOS does not have.
    expect(p.rimDiagonal, 1);
    expect(p.rimFalloff, 1);
    expect(p.sideLight, 0);
    expect(p.rimHairline, 0);
    expect(p.rimWidth, 1.25);
    expect(p.specular, lessThanOrEqualTo(0.5));
    expect(p.volumeSide, 0);
    expect(p.volumeEnds, 0);
  });

  test('only the lens lights its rim along a diagonal', () {
    for (final p in [
      LiquidGlassProfile.panel,
      LiquidGlassProfile.clear,
      LiquidGlassProfile.osdPill,
      LiquidGlassProfile.osdPanel,
    ]) {
      expect(p.rimDiagonal, 0);
      expect(p.rimFalloff, 0);
    }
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
