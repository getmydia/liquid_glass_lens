import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/core/liquid_geometry.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';
import 'package:liquid_glass_lens/src/render/glass_interaction.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';

/// A floating icon button over content (back, close) on Liquid Glass: a
/// glass circle with the Liquid Glass press feel. Elsewhere it is a plain
/// [IconButton].
///
/// The circle is [diameter] across (34 by default, the size of SwiftUI's
/// circular glass button), centred in a touch target of
/// [GlassTokens.iconButtonSize] (44); a tap in the margin around the circle
/// fires [onPressed] too. In a row shorter than the target plus
/// [GlassTokens.iconButtonInset] above and below, both shrink to fit.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.color,
    this.diameter,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;

  /// The glass circle's diameter on Liquid Glass. Unset,
  /// [GlassTokens.iconButtonGlassSize]; pass [LiquidGeometry.toolbarButton]
  /// (44) for a toolbar-sized circle.
  final double? diameter;

  /// The glyph size inside the circle: SwiftUI's glass button draws its
  /// symbol at about 17 points, which a Material icon reaches at 20.
  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context) {
    if (!GlassStyle.of(context)) {
      return IconButton(
        icon: icon,
        onPressed: onPressed,
        tooltip: tooltip,
        color: color,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final target = constraints.hasBoundedHeight
            ? math.min(
                GlassTokens.iconButtonSize,
                constraints.maxHeight - 2 * GlassTokens.iconButtonInset,
              )
            : GlassTokens.iconButtonSize;
        final size = math.min(
          diameter ?? GlassTokens.iconButtonGlassSize,
          target,
        );
        final circle = GlassInteraction(
          enabled: onPressed != null,
          child: SizedBox.square(
            dimension: size,
            child: GlassSurface.control(
              borderRadius: BorderRadius.circular(size / 2),
              child: Material(
                type: MaterialType.transparency,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: IconButton(
                  icon: icon,
                  iconSize: _iconSize,
                  onPressed: onPressed,
                  tooltip: tooltip,
                  color: color ?? GlassTheme.of(context).resolvedForeground,
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    splashFactory: NoSplash.splashFactory,
                    minimumSize: Size.square(size),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
            ),
          ),
        );
        final box = SizedBox.square(
          dimension: math.max(size, target),
          child: Center(child: circle),
        );
        if (onPressed == null || size >= target) return box;
        // The margin around the circle taps too; the IconButton keeps the
        // semantics.
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onPressed,
          child: box,
        );
      },
    );
  }
}
