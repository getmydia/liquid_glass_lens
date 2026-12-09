import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_uniforms.dart';
import 'package:liquid_glass_lens/src/render/glass_pointer.dart';

/// Smallest outer blur sigma, logical px. A zero-sigma blur layer is a no-op
/// that leaves the nested lens an empty texture (the clear profile rendered
/// black), and 0.5 is imperceptible.
const double kLiquidGlassMinBlurSigma = 0.5;

/// The Liquid Glass backdrop: bends, frosts and lights what is behind
/// [child]. Must sit inside a clip shaped like the surface (`GlassSurface`
/// puts it in a `ClipRRect`), or the backdrop pass covers the screen.
///
/// Two backdrop passes per surface: the blur and the lens, a `BackdropFilter`
/// nested inside the blur. Neither joins a `BackdropGroup` while the lens
/// runs (see [RenderLiquidGlass.paint]). Composing the two into one filter shifts the shader's
/// coordinates, so they stay separate layers.
///
/// Without a loaded shader (tests, or a load failure) it pushes the blur
/// alone and the child paints directly inside it.
class LiquidGlassFilter extends SingleChildRenderObjectWidget {
  const LiquidGlassFilter({
    super.key,
    required this.radius,
    required this.tint,
    this.adaptiveTintMax,
    this.grouped = false,
    this.profile = LiquidGlassProfile.lens,
    this.adaptiveLumaLow = GlassTokens.adaptiveLumaLow,
    this.adaptiveLumaHigh = GlassTokens.adaptiveLumaHigh,
    this.adaptiveRadius = GlassTokens.adaptiveRadius,
    this.zoom = 1,
    super.child,
  });

  /// The material: [LiquidGlassProfile.lens] for controls and pills,
  /// [LiquidGlassProfile.panel] for dialogs, sheets and side panes.
  final LiquidGlassProfile profile;

  /// Corner radius, logical pixels.
  final double radius;

  /// Tint colour with its opacity in alpha.
  final Color tint;

  /// Tint alpha over a bright backdrop, or null for a fixed tint.
  final double? adaptiveTintMax;

  /// Backdrop luma range over which the tint rises from its base to
  /// [adaptiveTintMax] (smoothstep). Defaults to
  /// [GlassTokens.adaptiveLumaLow] and [GlassTokens.adaptiveLumaHigh].
  final double adaptiveLumaLow;
  final double adaptiveLumaHigh;

  /// Spacing of the 3x3 grid the adaptive tint reads its luma from, logical
  /// pixels. Defaults to [GlassTokens.adaptiveRadius].
  final double adaptiveRadius;

  /// Magnification of the backdrop through the glass, about its centre.
  final double zoom;

  /// Share one backdrop pass with the enclosing `BackdropGroup`. Honoured
  /// only on the frosted path, without the lens.
  final bool grouped;

  LiquidGlassUniforms _uniforms(BuildContext context) {
    // A panel is not pressable: no rim boost, no press glow.
    final pointer = profile.interactive ? GlassPointer.maybeOf(context) : null;
    final boost = switch (pointer) {
      GlassPointer(pressed: true) => GlassTokens.pressSpecularBoost,
      GlassPointer(hovered: true) => GlassTokens.hoverSpecularBoost,
      _ => 0.0,
    };
    return LiquidGlassUniforms(
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      radius: radius,
      tint: tint,
      light: pointer?.light ?? GlassTokens.lightRest,
      specularBoost: boost,
      adaptiveMax: adaptiveTintMax,
      glow: pointer?.pressed == true ? GlassTokens.pressGlow : 0.0,
      profile: profile,
      adaptiveLumaLow: adaptiveLumaLow,
      adaptiveLumaHigh: adaptiveLumaHigh,
      adaptiveRadius: adaptiveRadius,
      zoom: zoom,
    );
  }

  BackdropKey? _key(BuildContext context) =>
      grouped ? BackdropGroup.of(context)?.backdropKey : null;

  @override
  RenderLiquidGlass createRenderObject(BuildContext context) =>
      RenderLiquidGlass(
        uniforms: _uniforms(context),
        backdropKey: _key(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderLiquidGlass renderObject,
  ) {
    renderObject
      ..uniforms = _uniforms(context)
      ..backdropKey = _key(context);
  }
}

/// Paints the blur as the outer [BackdropFilterLayer] and the lens as a
/// second [BackdropFilterLayer] nested inside it, holding the shader. The
/// blur keeps the `backdropKey` only when there is no lens.
class RenderLiquidGlass extends RenderProxyBox {
  RenderLiquidGlass({required this._uniforms, this._backdropKey});

  LiquidGlassUniforms get uniforms => _uniforms;
  LiquidGlassUniforms _uniforms;
  set uniforms(LiquidGlassUniforms value) {
    if (value == _uniforms) return;
    _uniforms = value;
    markNeedsPaint();
  }

  BackdropKey? get backdropKey => _backdropKey;
  BackdropKey? _backdropKey;
  set backdropKey(BackdropKey? value) {
    if (value == _backdropKey) return;
    _backdropKey = value;
    markNeedsPaint();
  }

  ui.FragmentShader? _shader;

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  BackdropFilterLayer? get layer => super.layer as BackdropFilterLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) {
      layer = null;
      _lens.layer = null;
      _wide.layer = null;
      _wideBlur.layer = null;
      _wideOpacity.layer = null;
      return;
    }
    final backdrop = layer ??= BackdropFilterLayer();
    final sigma = effectiveBlurSigma(_uniforms.profile);
    backdrop
      ..filter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma)
      // A grouped blur reads the group's shared backdrop, and the lens nested
      // in it then no longer finds the surface centred in its input: the rim
      // and highlights land against the wrong bounds, washing the surface out
      // and staying put while it scrolls. Only the frosted blur, with no lens,
      // shares the group's pass.
      ..backdropKey = LiquidGlassSupport.program == null ? _backdropKey : null;
    context.pushLayer(backdrop, _paintLens, offset);
  }

  /// The outer blur's sigma for [p], never below [kLiquidGlassMinBlurSigma].
  @visibleForTesting
  static double effectiveBlurSigma(LiquidGlassProfile p) =>
      p.blurSigma < kLiquidGlassMinBlurSigma
      ? kLiquidGlassMinBlurSigma
      : p.blurSigma;

  final LayerHandle<BackdropFilterLayer> _lens = LayerHandle();

  void _paintLens(PaintingContext context, Offset offset) {
    final program = LiquidGlassSupport.program;
    if (program == null) {
      _lens.layer = null;
      _wide.layer = null;
      _wideBlur.layer = null;
      _wideOpacity.layer = null;
      super.paint(context, offset);
      return;
    }
    final shader = _shader ??= program.fragmentShader();
    final p = _uniforms.profile;
    _uniforms.applyTo(shader, size, pass: p.twoPass ? 1 : 0);
    final lens = _lens.layer ??= BackdropFilterLayer();
    lens.filter = ui.ImageFilter.shader(shader);
    if (!p.twoPass) {
      _wide.layer = null;
      _wideBlur.layer = null;
      _wideOpacity.layer = null;
      context.pushLayer(lens, super.paint, offset);
      return;
    }
    final wideShader = _wideShader ??= program.fragmentShader();
    _uniforms.applyTo(wideShader, size, pass: 2);
    final blur = _wideBlur.layer ??= BackdropFilterLayer();
    blur.filter = ui.ImageFilter.blur(sigmaX: p.wideSigma, sigmaY: p.wideSigma);
    final lights = _wide.layer ??= BackdropFilterLayer();
    lights.filter = ui.ImageFilter.shader(wideShader);
    context.pushLayer(lens, (context, offset) {
      // The wide average: the blurred backdrop over the sharp pass at
      // 1 - sharpWeight, so the sharp pass keeps sharpWeight of its detail.
      _wideOpacity.layer = context.pushOpacity(
        offset,
        ((1 - p.sharpWeight) * 255).round(),
        (context, offset) => context.pushLayer(blur, (_, _) {}, offset),
        oldLayer: _wideOpacity.layer,
      );
      context.pushLayer(lights, super.paint, offset);
    }, offset);
  }

  final LayerHandle<BackdropFilterLayer> _wide = LayerHandle();
  final LayerHandle<BackdropFilterLayer> _wideBlur = LayerHandle();
  final LayerHandle<OpacityLayer> _wideOpacity = LayerHandle();
  ui.FragmentShader? _wideShader;

  @override
  void dispose() {
    _lens.layer = null;
    _wide.layer = null;
    _wideBlur.layer = null;
    _wideOpacity.layer = null;
    _shader?.dispose();
    _shader = null;
    _wideShader?.dispose();
    _wideShader = null;
    super.dispose();
  }
}
