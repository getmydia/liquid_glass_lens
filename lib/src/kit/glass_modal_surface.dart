import 'package:material_ui/material_ui.dart';

import 'package:liquid_glass_lens/src/core/liquid_glass_profile.dart';
import 'package:liquid_glass_lens/src/surface/glass_surface.dart';
import 'package:liquid_glass_lens/src/theme/glass_tokens.dart';

/// The modal glass the kit's popover, sheet and dialog sit on: the ambient
/// surface on the panel Liquid Glass profile, and frosted under the modal
/// blur and fill with the theme border at [GlassTokens.modalBorderAlpha]
/// where Liquid Glass is off or unavailable.
GlassSurface glassModalSurface({
  required BorderRadius borderRadius,
  Widget? child,
}) => GlassSurface(
  blurSigma: GlassTokens.modalBlurSigma,
  tint: GlassTint.surface,
  tintOpacity: GlassTokens.modalFillOpacity,
  liquidTintOpacity: GlassTokens.modalTintOpacity,
  liquidAdaptiveMax: GlassTokens.modalAdaptiveMax,
  liquidAdaptiveLumaLow: GlassTokens.modalAdaptiveLumaLow,
  liquidAdaptiveLumaHigh: GlassTokens.modalAdaptiveLumaHigh,
  liquidProfile: LiquidGlassProfile.panel,
  borderRadius: borderRadius,
  borderAlpha: GlassTokens.modalBorderAlpha,
  child: child,
);
