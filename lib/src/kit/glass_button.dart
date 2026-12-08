import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/core/liquid_geometry.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';
import 'package:liquid_glass_lens/src/render/glass_hit_target.dart';
import 'package:liquid_glass_lens/src/render/glass_interaction.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';

/// A text button floating over content on Liquid Glass: a neutral glass
/// capsule with a white label and the Liquid Glass press feel, or with
/// [prominent] a capsule filled with [GlassTheme.accent] (Apple's
/// `glassProminent` button). Elsewhere it is a plain [OutlinedButton], or a
/// [FilledButton] when [prominent].
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height,
    this.buttonKey,
    this.grouped = false,
    this.prominent = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// The control's height. Unset, it is [GlassTheme.buttonHeight] (40 by
  /// default) on Frosted and the kit's 34 pt Medium button on Liquid Glass;
  /// an explicit value wins on both.
  final double? height;

  /// Keys the tappable widget on both paths.
  final Key? buttonKey;

  /// Shares the enclosing `BackdropGroup`'s blur pass (glass path only).
  final bool grouped;

  /// The primary action: on Liquid Glass the capsule is filled with
  /// [GlassTheme.accent] and labelled in [GlassTheme.onAccent].
  final bool prominent;

  /// Horizontal padding of the glass capsule, and the gap between its icon
  /// and label, measured from SwiftUI's glass buttons.
  static const double _glassPadding = 14;
  static const double _glassIconGap = 6;

  /// A Material icon's box carries about a sixth of its size as padding, so
  /// a 20 pt icon draws a glyph as wide as SF Symbols' 17 pt play glyph and
  /// keeps the capsule's visible edge padding near SwiftUI's 14 pt.
  static const double _glassIconSize = 20;

  static const double _frostedHitTarget = 48;

  /// Opacity of a disabled glass label when the theme sets no
  /// [GlassTheme.foregroundDisabled].
  static const double _disabledLabelAlpha = 0.4;

  /// The Frosted outline. With [GlassTheme.directionalInput] the hairline
  /// holds in every state: the theme's focus builder draws the focus ring
  /// there, and a focus border would sit inside it as a second one.
  /// Elsewhere keyboard focus takes a 2px accent side.
  static WidgetStateProperty<BorderSide> _frostedSide(GlassTheme theme) {
    final hairline = BorderSide(color: theme.resolvedHairline);
    if (theme.directionalInput) {
      return WidgetStatePropertyAll(hairline);
    }
    final focused = BorderSide(color: theme.resolvedAccent, width: 2);
    return WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused) ? focused : hairline,
    );
  }

  /// The glass capsule. Enabled, it is [GlassSurface.control], whose tint
  /// adapts so the white label keeps 4.5:1 over any backdrop. Disabled, the
  /// label is meant to fade, so the tint stays at its clear base, as Apple's
  /// disabled glass buttons do.
  Widget _surface({
    required BorderRadius radius,
    required bool enabled,
    required Color? prominentColor,
    required Widget child,
  }) {
    if (enabled || prominentColor != null) {
      return GlassSurface.control(
        borderRadius: radius,
        prominentColor: prominentColor,
        grouped: grouped,
        child: child,
      );
    }
    return GlassSurface(
      blurSigma: GlassTokens.chromeBlurSigma,
      tint: GlassTint.surface,
      tintOpacity: GlassTokens.controlAdaptiveMax,
      liquidTintOpacity: GlassTokens.controlTintOpacity,
      borderRadius: radius,
      grouped: grouped,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final theme = GlassTheme.of(context);
    if (!GlassStyle.of(context)) {
      final frostedHeight = height ?? theme.resolvedButtonHeight;
      final style = OutlinedButton.styleFrom(
        minimumSize: Size(0, frostedHeight),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ).copyWith(side: _frostedSide(theme));
      final Widget button;
      if (prominent) {
        final filled = FilledButton.styleFrom(
          minimumSize: Size(0, frostedHeight),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        );
        button = icon == null
            ? FilledButton(
                key: buttonKey,
                onPressed: onPressed,
                style: filled,
                child: Text(label),
              )
            : FilledButton.icon(
                key: buttonKey,
                onPressed: onPressed,
                style: filled,
                icon: Icon(icon),
                label: Text(label),
              );
      } else {
        button = icon == null
            ? OutlinedButton(
                key: buttonKey,
                onPressed: onPressed,
                style: style,
                child: Text(label),
              )
            : OutlinedButton.icon(
                key: buttonKey,
                onPressed: onPressed,
                style: style,
                icon: Icon(icon),
                label: Text(label),
              );
      }
      final visual = theme.focus(
        context,
        theme.press(context, button, enabled: onPressed != null),
        BorderRadius.circular(theme.resolvedControlRadius),
      );
      // The visual is 40 high by default; touch keeps a 48 high target, and a tap in
      // the margin above or below fires the press too.
      // Padding rather than a centring wrapper: it passes the parent's width
      // constraints through, so a button under a tight width still fills it.
      final margin = math.max(0.0, (_frostedHitTarget - frostedHeight) / 2);
      final target = Padding(
        padding: EdgeInsets.symmetric(vertical: margin),
        child: visual,
      );
      if (onPressed == null) return target;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onPressed,
        child: target,
      );
    }
    final glassHeight = height ?? LiquidGeometry.buttonMedium;
    final radius = BorderRadius.circular(glassHeight / 2);
    final enabled = onPressed != null;
    final onFill = prominent ? theme.resolvedOnAccent : theme.resolvedOnGlass;
    // Disabled, the label fades into the glass as Apple's does, unless the
    // theme names a disabled colour.
    final foreground = enabled
        ? onFill
        : theme.foregroundDisabled ??
              onFill.withValues(alpha: _disabledLabelAlpha);
    final glass = GlassInteraction(
      enabled: enabled,
      child: _surface(
        radius: radius,
        enabled: enabled,
        prominentColor: prominent ? theme.resolvedAccent : null,
        child: Semantics(
          button: true,
          enabled: onPressed != null,
          label: label,
          excludeSemantics: true,
          onTap: onPressed,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: buttonKey,
              onTap: onPressed,
              borderRadius: radius,
              splashFactory: NoSplash.splashFactory,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: glassHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _glassPadding,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: _glassIconSize, color: foreground),
                        const SizedBox(width: _glassIconGap),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: theme.resolvedFontFamily,
                          fontSize: 17,
                          fontWeight: FontWeight.w400,
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return GlassHitTarget(
      height: glassHeight,
      onTap: onPressed,
      child: theme.focus(context, glass, radius),
    );
  }
}
