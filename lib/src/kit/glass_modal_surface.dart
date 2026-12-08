import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_lens/src/a11y/glass_accessibility.dart';
import 'package:liquid_glass_lens/src/core/glass_style.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/core/liquid_glass_support.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';
import 'package:liquid_glass_lens/src/theme/glass_theme.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';

/// The modal glass the kit's popover, sheet and dialog sit on: the ambient
/// surface on the panel Liquid Glass profile, and frosted under the modal
/// blur and fill with the theme border at [GlassTokens.modalBorderAlpha]
/// where Liquid Glass is off or unavailable. The [child] is wrapped in
/// [GlassModalContent].
GlassSurface glassModalSurface({
  required BorderRadius borderRadius,
  Widget? child,
}) => GlassSurface(
  blurSigma: GlassTokens.modalBlurSigma,
  tint: GlassTint.surface,
  tintOpacity: GlassTokens.modalFillOpacity,
  liquidTintOpacity: GlassTokens.modalTintOpacity,
  // The panel profile's frost is the fill, as on iOS: no adaptive darkening.
  liquidAdaptiveLumaLow: GlassTokens.modalAdaptiveLumaLow,
  liquidAdaptiveLumaHigh: GlassTokens.modalAdaptiveLumaHigh,
  liquidProfile: LiquidGlassProfile.panel,
  borderRadius: borderRadius,
  borderAlpha: GlassTokens.modalBorderAlpha,
  child: child == null ? null : GlassModalContent(child: child),
);

/// App content on modal glass: [child] passed through
/// [GlassTheme.modalContentBuilder] while the glass renders as Liquid Glass
/// (the [GlassStyle] is liquid, the shader is available and Reduce
/// Transparency is off), and [child] unchanged otherwise.
///
/// [glassModalSurface] applies it; wrap the child of an app's own modal
/// glass surface in it too.
class GlassModalContent extends StatelessWidget {
  const GlassModalContent({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final liquid =
        GlassStyle.of(context) &&
        LiquidGlassSupport.available &&
        !GlassAccessibilityScope.of(context).reduceTransparency;
    if (!liquid) return child;
    return GlassTheme.of(context).modalContent(context, child);
  }
}
