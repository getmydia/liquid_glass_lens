import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/core/liquid_geometry.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/render/liquid_glass_filter.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';

/// A slider with Apple's knob on Liquid Glass: a solid white capsule at
/// rest that turns into a clear Liquid Glass lens while dragged. Elsewhere it
/// is the plain Material [Slider], with the same arguments.
///
/// On Liquid Glass the Material slider still owns the track and every
/// gesture, with its thumb and overlay hidden. The knob is painted over it
/// and ignores pointers. Unset, the active track takes [GlassTheme.accent]
/// and the inactive track [GlassTheme.foreground] at a quarter opacity.
class GlassSlider extends StatefulWidget {
  const GlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.activeColor,
    this.inactiveColor,
    @visibleForTesting this.debugThumbShape,
    @visibleForTesting this.debugHeld = false,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final Color? activeColor;
  final Color? inactiveColor;

  /// Replaces the hidden thumb on Liquid Glass so a test can record where
  /// Material places its own thumb. Production leaves it null.
  final SliderComponentShape? debugThumbShape;

  /// Draws the knob as if a finger held it, for tool/lab's slider scene.
  final bool debugHeld;

  @override
  State<GlassSlider> createState() => _GlassSliderState();
}

class _GlassSliderState extends State<GlassSlider> {
  static const double _knobWidth = LiquidGeometry.sliderKnobWidth;
  static const double _knobHeight = LiquidGeometry.sliderKnobHeight;
  static const double _knobRadius = _knobHeight / 2;

  /// Track height Material falls back to when no theme sets one.
  static const double _defaultTrackHeight = 4;

  /// Knob opacity when `onChanged` is null.
  static const double _disabledOpacity = 0.5;

  /// Opacity of the default inactive track on Liquid Glass.
  static const double _inactiveTrackAlpha = 0.25;

  bool _dragging = false;
  bool _focused = false;

  /// Distance from the start edge to the knob's left edge in a slider
  /// [width] wide, in the slider's own text direction. The theme pads the
  /// track by half a knob each side. The rest mirrors the Material slider's
  /// thumb placement (`_calcThumbCenter`): a rounded track keeps the thumb a
  /// track radius inside each end, and a discrete one travels
  /// `trackWidth - trackHeight`.
  double _knobStart(BuildContext context, double width) {
    final span = widget.max - widget.min;
    final t = span <= 0
        ? 0.0
        : ((widget.value - widget.min) / span).clamp(0.0, 1.0);
    final theme = SliderTheme.of(context);
    final rounded =
        (theme.trackShape ?? const RoundedRectSliderTrackShape()).isRounded;
    final trackHeight = theme.trackHeight ?? _defaultTrackHeight;
    final inset = rounded ? trackHeight : 0.0;
    final trackStart = _knobWidth / 2;
    final trackWidth = width - _knobWidth;
    final discrete = (widget.divisions ?? 0) > 0;
    final position = discrete
        ? trackStart + t * (trackWidth - inset) + inset / 2
        : trackStart + t * trackWidth;
    final lo = trackStart + inset / 2;
    final hi = trackStart + trackWidth - inset / 2;
    final centre = hi < lo ? position : position.clamp(lo, hi);
    return centre - _knobWidth / 2;
  }

  Widget _slider(
    BuildContext context, {
    required bool glass,
    bool unbounded = false,
  }) {
    final slider = Slider(
      value: widget.value,
      onChanged: widget.onChanged,
      onChangeStart: glass
          ? (v) {
              setState(() => _dragging = true);
              widget.onChangeStart?.call(v);
            }
          : widget.onChangeStart,
      onChangeEnd: glass
          ? (v) {
              setState(() => _dragging = false);
              widget.onChangeEnd?.call(v);
            }
          : widget.onChangeEnd,
      min: widget.min,
      max: widget.max,
      divisions: widget.divisions,
      label: widget.label,
      activeColor: glass
          ? widget.activeColor ?? GlassTheme.of(context).resolvedAccent
          : widget.activeColor,
      inactiveColor: glass
          ? widget.inactiveColor ??
                GlassTheme.of(context).resolvedForeground
                    .withValues(alpha: _inactiveTrackAlpha)
          : widget.inactiveColor,
    );
    if (!glass) return slider;
    final theme = SliderTheme.of(context);
    final themed = SliderTheme(
      data: theme.copyWith(
        thumbShape: widget.debugThumbShape ?? SliderComponentShape.noThumb,
        overlayShape: SliderComponentShape.noOverlay,
        padding: const EdgeInsets.symmetric(horizontal: _knobWidth / 2),
      ),
      child: slider,
    );
    if (!unbounded) return themed;
    // Under a padded theme the Material slider sizes itself from its thumb,
    // which is hidden, and ignores a minimum height. Without a bounded height
    // it would shrink to its track and squash the knob, so give it the touch
    // height its overlay used to (never less than the knob).
    final overlay = (theme.overlayShape ?? const RoundSliderOverlayShape())
        .getPreferredSize(true, false);
    return SizedBox(
      height: math.max(overlay.height, _knobHeight),
      child: themed,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!GlassStyle.of(context)) return _slider(context, glass: false);
    final opaque = GlassAccessibilityScope.of(context).reduceTransparency;
    final ring =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    // Focus reports from the slider below; this node never takes focus.
    final enabled = widget.onChanged != null;
    final held = enabled && (_dragging || widget.debugHeld);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Without a bounded width the slider lays out at its own width and
          // there is no track to place a knob on, so draw the bare slider.
          final knobPlaced = constraints.hasBoundedWidth;
          return Stack(
            alignment: AlignmentDirectional.centerStart,
            // The held knob grows past the track's ends.
            clipBehavior: Clip.none,
            children: [
              _slider(
                context,
                glass: true,
                unbounded: !constraints.hasBoundedHeight,
              ),
              if (knobPlaced)
                PositionedDirectional(
                  start: _knobStart(context, constraints.maxWidth),
                  top: 0,
                  bottom: 0,
                  width: _knobWidth,
                  child: ExcludeSemantics(
                    child: IgnorePointer(
                      child: OverflowBox(
                        minWidth: 0,
                        minHeight: 0,
                        maxWidth: double.infinity,
                        maxHeight: double.infinity,
                        child: Opacity(
                          opacity: enabled ? 1.0 : _disabledOpacity,
                          // Held, the knob grows (in layout, so the lens
                          // keeps its geometry) and magnifies the track.
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: held ? 1.0 : 0.0),
                            duration: GlassTokens.sliderHeldDuration,
                            curve: GlassTokens.pressCurve,
                            builder: (context, t, _) => _Knob(
                              opaque: opaque,
                              ring: ring,
                              clear: held,
                              scale: 1 + (GlassTokens.sliderHeldScale - 1) * t,
                              zoom: 1 + (GlassTokens.sliderHeldZoom - 1) * t,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Knob extends StatelessWidget {
  const _Knob({
    required this.opaque,
    required this.ring,
    required this.clear,
    this.scale = 1,
    this.zoom = 1,
  });

  /// Size relative to the resting knob.
  final double scale;

  /// Magnification of the backdrop through the lens.
  final double zoom;

  /// Reduce Transparency: no lens, a flat white knob.
  final bool opaque;

  /// While dragged the knob drops its white fill and shows the lens.
  final bool clear;

  /// Keyboard focus: the same white ring `FocusHighlight` draws.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final knobRadius = _GlassSliderState._knobRadius * scale;
    final radius = BorderRadius.all(Radius.circular(knobRadius));
    final filled = opaque || !clear || LiquidGlassSupport.program == null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: LiquidGlassProfile.clear.shadow,
      ),
      child: DecoratedBox(
        key: ring ? const Key('glass-slider-focus-ring') : null,
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: ring
              ? Border.all(color: Colors.white.withValues(alpha: 0.6), width: 2)
              : null,
        ),
        child: SizedBox(
          width: _GlassSliderState._knobWidth * scale,
          height: _GlassSliderState._knobHeight * scale,
          child: ClipRRect(
            borderRadius: radius,
            child: opaque
                ? const _KnobFill()
                : LiquidGlassFilter(
                    radius: knobRadius,
                    zoom: zoom,
                    tint: const Color(0x00FFFFFF),
                    profile: LiquidGlassProfile.clear,
                    // The lens paints only with a child: an empty box keeps
                    // it while the white fill is gone.
                    child: filled ? const _KnobFill() : const SizedBox.expand(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _KnobFill extends StatelessWidget {
  const _KnobFill();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    key: Key('glass-slider-knob-fill'),
    decoration: BoxDecoration(
      color: Color.fromRGBO(255, 255, 255, GlassTokens.knobFillOpacity),
    ),
    child: SizedBox.expand(),
  );
}
