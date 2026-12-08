import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/core/liquid_geometry.dart';
import 'package:liquid_glass_lens/src/kit/glass_modal_surface.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';

/// The popover's card: modal glass on Liquid Glass, the elevated
/// `surfaceVariant` Material elsewhere (the source picker's previous look).
class GlassPopoverSurface extends StatelessWidget {
  const GlassPopoverSurface({super.key, required this.child});

  final Widget child;

  /// Height of a one-line `ListTile` in the glass popover.
  static const double _rowHeight = 48;

  @override
  Widget build(BuildContext context) {
    if (!GlassStyle.of(context)) {
      return Material(
        color: GlassTheme.of(context).resolvedSurfaceVariant,
        elevation: 8,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
    }
    return glassModalSurface(
      borderRadius: BorderRadius.circular(LiquidGeometry.menuRadius),
      // Menu rows at Apple's 48 point pitch rather than Material's 56.
      child: Material(
        type: MaterialType.transparency,
        child: ListTileTheme.merge(
          minTileHeight: _rowHeight,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          child: child,
        ),
      ),
    );
  }
}
