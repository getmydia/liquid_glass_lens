import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_lens/src/theme/glass_theme.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/render/dry_liquid_glass.dart';
import 'package:liquid_glass_lens/src/render/liquid_glass_filter.dart';
import 'package:liquid_glass_lens/src/surface/osd_glass.dart';

/// Which ambient tint colour a glass surface fills with.
enum GlassTint { ground, surface }

/// The OSD surface's Liquid Glass role: a pill takes the lens and the control
/// tokens, a panel (card, sheet, dialog) the panel profile and modal tokens.
enum OsdRole { pill, panel }

/// A single reusable glass surface: Liquid Glass where the style and the
/// shader allow it, a frosted backdrop blur under a translucent fill
/// otherwise, and a no-live-blur faux-glass variant for scrolling-quantity
/// content.
///
/// The frosted path is `RepaintBoundary > ClipRRect > BackdropFilter > fill`,
/// so live blur stays isolated to small fixed-position chrome and the blur
/// region repaints independently of surrounding content. When [live] is
/// false (see [GlassSurface.faux]) the [BackdropFilter] is omitted entirely
/// (`RepaintBoundary > ClipRRect > fill`), so no blur pass is created for
/// rails, grids, and other content that appears in scrolling quantity.
///
/// Blur sigmas, fill opacities and the rim come from [GlassTokens]; colours
/// come from the nearest [GlassTheme].
///
/// The named constructors ([GlassSurface.chrome], [GlassSurface.sidebar],
/// [GlassSurface.control], [GlassSurface.hoverOverlay], [GlassSurface.faux])
/// reproduce the established treatments; the unnamed constructor is
/// available for bespoke surfaces, an app's own named roles among them.
///
/// When several real-blur surfaces are visible at once, wrap them in a
/// [BackdropGroup] and pass `grouped: true` so they share a single backdrop
/// rendering pass (uses [BackdropFilter.grouped]). Faux surfaces ignore
/// [grouped]: there is no backdrop pass to share.
///
/// A surface with a [tint] fills with the ambient tint
/// ([GlassTheme.ambientTint]). [GlassSurface.chrome], [GlassSurface.sidebar]
/// and [GlassSurface.control] do; faux and hoverOverlay do not.
///
/// A surface with a [liquidTintOpacity] takes the Liquid Glass recipe
/// (`LiquidGlassFilter`) under `GlassStyle(liquid: true)` when
/// `LiquidGlassSupport.available`, and an opaque fill when Reduce
/// Transparency is on. Its tint adapts to the backdrop up to
/// [liquidAdaptiveMax]; a white prominent control never adapts. On Liquid
/// Glass a surface with no [shadows] casts its profile's shadow
/// ([LiquidGlassProfile.shadow]). With [liquidScrollEdge] the Liquid Glass
/// branch is Apple's scroll edge instead: a plain blur under a ground
/// gradient.
///
/// A surface with an [osdRole] follows `OsdGlass.of`: off keeps the surface
/// as constructed, sampled takes the Liquid Glass recipe tinted with
/// [GlassTokens.osdTint], and dry (macOS surface output, no shader) paints
/// `DryLiquidGlass`. Its shadows are kept in every mode.
class GlassSurface extends StatelessWidget {
  /// Gaussian blur sigma applied behind the surface. Ignored when [live] is
  /// false.
  final double blurSigma;

  /// Whether to render a live [BackdropFilter] (real glass) or omit it
  /// (faux-glass, R8). Defaults to true.
  final bool live;

  /// Solid fill painted over the blur. Ignored when [gradient] is set.
  final Color? fillColor;

  /// Optional gradient fill painted over the blur (e.g. the card hover scrim).
  /// Takes precedence over [fillColor] when both are provided.
  final Gradient? gradient;

  /// Corner radius for the clip and border.
  final BorderRadius borderRadius;

  /// Optional border drawn on the fill.
  final BoxBorder? border;

  /// When set and [border] is null, a one-pixel border in the [GlassTheme]
  /// border colour at this alpha. Resolved in [build] so it follows the
  /// active theme.
  final double? paletteBorderAlpha;

  /// Whether to participate in an enclosing [BackdropGroup] for a shared
  /// rendering pass. Requires a [BackdropGroup] ancestor. No-op when [live] is
  /// false.
  final bool grouped;

  /// Drop shadow painted *outside* the clip, so it is not cut off. Empty
  /// (the default for every named constructor) paints nothing and adds no
  /// widget.
  final List<BoxShadow> shadows;

  /// When set and [fillColor] and [gradient] are null, the fill is this
  /// colour of the ambient tint ([GlassTheme.ambientTint]) at [tintOpacity].
  final GlassTint? tint;
  final double tintOpacity;

  /// Tint opacity on the Liquid Glass recipe. Null means this surface never
  /// takes it: of the named constructors only [GlassSurface.chrome],
  /// [GlassSurface.sidebar] and [GlassSurface.control] set it, so faux and
  /// the hover overlay are excluded by construction. An OSD surface takes
  /// glass through [osdRole] instead.
  final double? liquidTintOpacity;

  /// Upper bound the Liquid Glass tint may adapt to; null keeps it fixed.
  final double? liquidAdaptiveMax;

  /// Paint the Liquid Glass branch as a scroll edge band (blur plus ground
  /// gradient) instead of the glass shader.
  final bool liquidScrollEdge;

  /// The Liquid Glass material: the lens for controls and pills, the panel
  /// for dialogs, sheets and the floating sidebar. Ignored off Liquid Glass.
  final LiquidGlassProfile liquidProfile;

  /// Marks an on-screen-display surface; picks the glass tokens when
  /// `OsdGlass.of` is not off.
  final OsdRole? osdRole;

  final Widget? child;

  const GlassSurface({
    super.key,
    required this.blurSigma,
    this.live = true,
    this.fillColor,
    this.gradient,
    this.borderRadius = BorderRadius.zero,
    this.border,
    this.paletteBorderAlpha,
    this.grouped = false,
    this.shadows = const <BoxShadow>[],
    this.tint,
    this.tintOpacity = GlassTokens.chromeFillOpacity,
    this.liquidTintOpacity,
    this.liquidAdaptiveMax,
    this.liquidScrollEdge = false,
    this.liquidProfile = LiquidGlassProfile.lens,
    this.osdRole,
    this.child,
  });

  /// Chrome glass that follows the ambient tint: the bottom dock pill and the
  /// cast pill. Fill is the tint's surface at [opacity].
  const GlassSurface.chrome({
    Key? key,
    double opacity = GlassTokens.chromeFillOpacity,
    BorderRadius borderRadius = BorderRadius.zero,
    BoxBorder? border,
    List<BoxShadow> shadows = const <BoxShadow>[],
    bool grouped = false,
    Widget? child,
  }) : this(
         key: key,
         blurSigma: GlassTokens.chromeBlurSigma,
         tint: GlassTint.surface,
         tintOpacity: opacity,
         liquidTintOpacity: GlassTokens.chromeTintOpacity,
         liquidAdaptiveMax: GlassTokens.chromeAdaptiveMax,
         borderRadius: borderRadius,
         border: border,
         shadows: shadows,
         grouped: grouped,
         child: child,
       );

  /// The floating sidebar and drawer: [GlassSurface.chrome]'s recipe on the
  /// panel Liquid Glass profile, so a full-height pane reads as frosted glass
  /// rather than a lit lens. Keep its tint, opacity and blur in step with
  /// [GlassSurface.chrome].
  const GlassSurface.sidebar({
    Key? key,
    double opacity = GlassTokens.chromeFillOpacity,
    BorderRadius borderRadius = BorderRadius.zero,
    BoxBorder? border,
    List<BoxShadow> shadows = const <BoxShadow>[],
    bool grouped = false,
    Widget? child,
  }) : this(
         key: key,
         blurSigma: GlassTokens.chromeBlurSigma,
         tint: GlassTint.surface,
         tintOpacity: opacity,
         liquidTintOpacity: GlassTokens.chromeTintOpacity,
         liquidAdaptiveMax: GlassTokens.chromeAdaptiveMax,
         liquidProfile: LiquidGlassProfile.panel,
         borderRadius: borderRadius,
         border: border,
         shadows: shadows,
         grouped: grouped,
         child: child,
       );

  /// A floating control: a circle or capsule over content (back, close,
  /// cast, Play; the white prominent pill with [prominentColor]). Casts the
  /// lens shadow on Liquid Glass. Only used on Liquid Glass; the
  /// control widgets render Material elsewhere.
  GlassSurface.control({
    Key? key,
    required BorderRadius borderRadius,
    Color? prominentColor,
    bool grouped = false,
    Widget? child,
  }) : this(
         key: key,
         blurSigma: GlassTokens.chromeBlurSigma,
         fillColor: prominentColor?.withValues(
           alpha: GlassTokens.prominentTintOpacity,
         ),
         tint: prominentColor == null ? GlassTint.surface : null,
         // The frosted fallback cannot adapt, so it fills at the alpha white
         // control labels are rated at over pure white.
         tintOpacity: GlassTokens.controlAdaptiveMax,
         liquidTintOpacity: prominentColor != null
             ? GlassTokens.prominentTintOpacity
             : GlassTokens.controlTintOpacity,
         liquidAdaptiveMax: prominentColor != null
             ? null
             : GlassTokens.controlAdaptiveMax,
         borderRadius: borderRadius,
         grouped: grouped,
         child: child,
       );

  /// Media-card hover overlay glass: hover blur sigma, vertical black gradient
  /// (0.3 -> 0.6), radius 12.
  GlassSurface.hoverOverlay({
    Key? key,
    BorderRadius? borderRadius,
    bool grouped = false,
    Widget? child,
  }) : this(
         key: key,
         blurSigma: GlassTokens.hoverOverlayBlurSigma,
         gradient: LinearGradient(
           begin: Alignment.topCenter,
           end: Alignment.bottomCenter,
           colors: [
             Colors.black.withValues(alpha: 0.3),
             Colors.black.withValues(alpha: 0.6),
           ],
         ),
         borderRadius: borderRadius ?? BorderRadius.circular(12),
         grouped: grouped,
         child: child,
       );

  /// Faux-glass: a token-driven translucent surface with **no** live blur
  /// ([BackdropFilter] is omitted). Used for surfaces that appear in scrolling
  /// quantity — rails, grids, per-card overlays — where a live blur pass would
  /// be too expensive on Flutter web (R8). Renders the translucent [fillColor]
  /// (or [gradient]) plus, by default, the light rim token as a 1px edge.
  ///
  /// Pass `showRim: false` to drop the rim (e.g. a darkening scrim over a
  /// poster that should not gain a visible border).
  const GlassSurface.faux({
    Key? key,
    Color? fillColor,
    Gradient? gradient,
    BorderRadius? borderRadius,
    bool showRim = true,
    Widget? child,
  }) : this(
         key: key,
         blurSigma: 0,
         live: false,
         fillColor: fillColor,
         gradient: gradient,
         borderRadius: borderRadius ?? BorderRadius.zero,
         border: showRim
             ? const Border.fromBorderSide(
                 BorderSide(
                   color: GlassTokens.rimColor,
                   width: GlassTokens.rimWidth,
                 ),
               )
             : null,
         child: child,
       );

  @override
  Widget build(BuildContext context) {
    final role = osdRole;
    if (role != null) {
      final mode = OsdGlass.of(context);
      if (mode != OsdGlassMode.off) {
        return _withShadow(_osdGlass(context, role, mode), shadows);
      }
    }
    final base = _baseColor(context);
    final liquidOpacity = liquidTintOpacity;
    final alpha = paletteBorderAlpha;
    final resolvedBorder =
        border ??
        (alpha == null
            ? null
            : Border.all(
                color: GlassTheme.of(context).resolvedBorder
                    .withValues(alpha: alpha),
              ));
    final cast = _castShadows(context);
    if (liquidOpacity != null && base != null) {
      final access = GlassAccessibilityScope.of(context);
      if (access.reduceTransparency) {
        return _withShadow(
          _solid(base.withValues(alpha: 1), resolvedBorder),
          cast,
        );
      }
      if (GlassStyle.of(context) && LiquidGlassSupport.available) {
        return _withShadow(
          liquidScrollEdge
              ? _scrollEdge(context, base, access)
              : _liquid(context, base, liquidOpacity, access),
          cast,
        );
      }
    }
    final fill =
        fillColor ??
        (gradient != null ? null : base?.withValues(alpha: tintOpacity));
    return _withShadow(_surface(fill, resolvedBorder), cast);
  }

  Widget _osdGlass(BuildContext context, OsdRole role, OsdGlassMode mode) {
    final access = GlassAccessibilityScope.of(context);
    final pill = role == OsdRole.pill;
    if (mode == OsdGlassMode.dry) {
      return RepaintBoundary(
        child: DryLiquidGlass(
          borderRadius: borderRadius,
          tint: GlassTokens.osdTint.withValues(
            alpha: pill
                ? GlassTokens.dryTintOpacity
                : GlassTokens.dryPanelTintOpacity,
          ),
          profile: liquidProfile,
          increaseContrast: access.increaseContrast,
          child: child,
        ),
      );
    }
    return _liquid(
      context,
      GlassTokens.osdTint,
      pill ? GlassTokens.controlTintOpacity : GlassTokens.modalTintOpacity,
      access,
    );
  }

  /// The shadows this surface casts. A Liquid Glass styled surface with no
  /// [shadows] casts its profile's shadow on every branch it can take (glass,
  /// Reduce Transparency solid, frosted fallback), so the lift survives when
  /// the glass does not. The scroll edge casts none, and the Frosted style
  /// keeps [shadows] as passed.
  List<BoxShadow> _castShadows(BuildContext context) {
    final lift =
        shadows.isEmpty &&
        liquidTintOpacity != null &&
        !liquidScrollEdge &&
        GlassStyle.of(context);
    return lift ? liquidProfile.shadow : shadows;
  }

  /// The surface's colour before opacity: [fillColor] or the ambient tint.
  Color? _baseColor(BuildContext context) {
    final fill = fillColor;
    if (fill != null) return fill.withValues(alpha: 1);
    final tint = this.tint;
    if (tint == null || gradient != null) return null;
    final colors = GlassTheme.of(context).ambientTint(context);
    return switch (tint) {
      GlassTint.ground => colors.ground,
      GlassTint.surface => colors.surface,
    };
  }

  /// Reduce Transparency: an opaque fill, no backdrop pass.
  Widget _solid(Color color, BoxBorder? border) =>
      ClipRRect(borderRadius: borderRadius, child: _fill(color, border));

  Widget _liquid(
    BuildContext context,
    Color base,
    double opacity,
    GlassAccessibility access,
  ) {
    final boost = access.increaseContrast
        ? GlassTokens.highContrastTintBoost
        : 0.0;
    final adaptiveMax = liquidAdaptiveMax;
    final alpha = (opacity + boost).clamp(0.0, 1.0);
    final rim = access.increaseContrast
        ? Border.all(
            color: GlassTheme.of(context).resolvedForeground
                .withValues(alpha: GlassTokens.highContrastRimAlpha),
            width: GlassTokens.rimWidth,
          )
        : null;
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: borderRadius,
        child: LiquidGlassFilter(
          radius: borderRadius.topLeft.x,
          tint: base.withValues(alpha: alpha),
          adaptiveTintMax: adaptiveMax == null
              ? null
              : (adaptiveMax + boost).clamp(0.0, 1.0),
          grouped: grouped,
          profile: liquidProfile,
          // The shader paints the tint; this box only carries the rim
          // and the child.
          child: DecoratedBox(
            decoration: BoxDecoration(borderRadius: borderRadius, border: rim),
            child: child,
          ),
        ),
      ),
    );
  }

  /// The toolbar on Liquid Glass: Apple's hard scroll edge. A plain blur
  /// under a ground gradient, opaque enough at the top for the title and
  /// clearer at the bottom so the glass chips there see the content.
  Widget _scrollEdge(
    BuildContext context,
    Color base,
    GlassAccessibility access,
  ) {
    final boost = access.increaseContrast
        ? GlassTokens.highContrastTintBoost
        : 0.0;
    double a(double v) => (v + boost).clamp(0.0, 1.0);
    final top = base.withValues(alpha: a(GlassTokens.scrollEdgeTopOpacity));
    final filter = ImageFilter.blur(
      sigmaX: GlassTokens.scrollEdgeBlurSigma,
      sigmaY: GlassTokens.scrollEdgeBlurSigma,
    );
    final fill = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.6, 1.0],
          colors: [
            top,
            top,
            base.withValues(alpha: a(GlassTokens.scrollEdgeBottomOpacity)),
          ],
        ),
      ),
      child: child,
    );
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: borderRadius,
        child: grouped
            ? BackdropFilter.grouped(filter: filter, child: fill)
            : BackdropFilter(filter: filter, child: fill),
      ),
    );
  }

  Widget _withShadow(Widget surface, List<BoxShadow> shadows) {
    if (shadows.isEmpty) return surface;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: borderRadius, boxShadow: shadows),
      child: surface,
    );
  }

  Widget _surface(Color? fill, BoxBorder? border) {
    // Faux-glass: no BackdropFilter at all (R8).
    if (!live) {
      return RepaintBoundary(
        child: ClipRRect(
          borderRadius: borderRadius,
          child: _fill(fill, border),
        ),
      );
    }

    final filter = ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma);
    final backdrop = grouped
        ? BackdropFilter.grouped(filter: filter, child: _fill(fill, border))
        : BackdropFilter(filter: filter, child: _fill(fill, border));

    return RepaintBoundary(
      child: ClipRRect(borderRadius: borderRadius, child: backdrop),
    );
  }

  Widget _fill(Color? fill, BoxBorder? border) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? fill : null,
        gradient: gradient,
        borderRadius: borderRadius,
        border: border,
      ),
      child: child,
    );
  }
}
