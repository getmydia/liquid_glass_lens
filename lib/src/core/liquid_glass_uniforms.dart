import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';

/// The Liquid Glass shader's uniforms for one surface, in the order
/// `shaders/liquid_glass.frag` declares them after `uSize`.
@immutable
class LiquidGlassUniforms {
  const LiquidGlassUniforms({
    required this.devicePixelRatio,
    required this.radius,
    required this.tint,
    this.light = GlassTokens.lightRest,
    this.specularBoost = 0,
    this.adaptiveMax,
    this.glow = 0,
    this.profile = LiquidGlassProfile.lens,
    this.adaptiveLumaLow = GlassTokens.adaptiveLumaLow,
    this.adaptiveLumaHigh = GlassTokens.adaptiveLumaHigh,
    this.adaptiveRadius = GlassTokens.adaptiveRadius,
    this.zoom = 1,
  });

  /// `uSize` (floats 0 and 1) is set by the engine for `ImageFilter.shader`.
  static const int firstIndex = 2;

  final double devicePixelRatio;

  /// Corner radius, logical pixels.
  final double radius;

  /// Tint colour with its opacity in alpha.
  final Color tint;

  /// Light position as a fraction of the surface.
  final Offset light;

  /// Added to the profile's specular (hover, press).
  final double specularBoost;

  /// Tint alpha over a bright backdrop; null keeps the tint fixed.
  final double? adaptiveMax;

  /// Press glow under the light position.
  final double glow;

  /// The material's shader values.
  final LiquidGlassProfile profile;

  /// Backdrop luma range over which the tint rises to [adaptiveMax].
  final double adaptiveLumaLow;
  final double adaptiveLumaHigh;

  /// Spacing of the 3x3 grid the adaptive tint reads its luma from,
  /// logical pixels.
  final double adaptiveRadius;

  /// Magnification of the backdrop seen through the surface, about its
  /// centre: 1 shows it at its own size.
  final double zoom;

  /// The edge band for [p] on a surface of [size] with corner [radius],
  /// logical pixels: the kit's depth scaled by the corner radius, capped at
  /// half the short side so a capsule's band never crosses its centre.
  static double edgeBandFor(LiquidGlassProfile p, double radius, Size size) =>
      math.min(p.depth * radius, math.min(size.width, size.height) / 2);

  List<double> toFloats(Size size, {int pass = 0}) {
    final dpr = devicePixelRatio;
    final p = profile;
    final band = edgeBandFor(p, radius, size);
    return <double>[
      size.width * dpr,
      size.height * dpr,
      radius * dpr,
      band * dpr,
      p.distortion * band * dpr,
      p.dispersion,
      p.saturation,
      p.brightness,
      p.specular + specularBoost,
      p.rimWidth * dpr,
      light.dx,
      light.dy,
      tint.r,
      tint.g,
      tint.b,
      tint.a,
      p.innerGlow,
      adaptiveMax ?? tint.a,
      adaptiveLumaLow,
      adaptiveLumaHigh,
      glow,
      GlassTokens.pressGlowRadius,
      adaptiveRadius * dpr,
      p.rimHairline,
      p.bottomLight,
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
      p.innerGlowWidth * dpr,
      p.rimExponent,
      p.lightDimTop,
      p.lightDimBottom,
      p.frostCurve,
      p.frostChromaLight ?? p.frostChroma,
      p.dome,
      p.bottomShade,
      p.bottomShadeWidth * dpr,
      p.lensExponent,
      pass.toDouble(),
      // The lights pass reads the already-mixed body: it keeps none of it
      // through the blend.
      pass == 2 ? 0 : p.sharpWeight,
      zoom,
      0,
    ];
  }

  /// [pass]: 0 for a single-pass surface, 1 and 2 for the sharp and wide
  /// passes of a [LiquidGlassProfile.twoPass] one.
  void applyTo(ui.FragmentShader shader, Size size, {int pass = 0}) {
    final floats = toFloats(size, pass: pass);
    for (var i = 0; i < floats.length; i++) {
      shader.setFloat(firstIndex + i, floats[i]);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is LiquidGlassUniforms &&
      other.devicePixelRatio == devicePixelRatio &&
      other.radius == radius &&
      other.tint == tint &&
      other.light == light &&
      other.specularBoost == specularBoost &&
      other.adaptiveMax == adaptiveMax &&
      other.glow == glow &&
      other.profile == profile &&
      other.adaptiveLumaLow == adaptiveLumaLow &&
      other.adaptiveLumaHigh == adaptiveLumaHigh &&
      other.adaptiveRadius == adaptiveRadius &&
      other.zoom == zoom;

  @override
  int get hashCode => Object.hash(
    devicePixelRatio,
    radius,
    tint,
    light,
    specularBoost,
    adaptiveMax,
    glow,
    profile,
    adaptiveLumaLow,
    adaptiveLumaHigh,
    adaptiveRadius,
    zoom,
  );
}
