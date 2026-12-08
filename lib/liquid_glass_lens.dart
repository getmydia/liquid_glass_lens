/// Liquid Glass for Flutter: a refracting lens shader with glass surfaces and
/// controls built on it.
///
/// See the package README for setup, and `doc/liquid-glass.md` for how the
/// material, its profiles and its accessibility handling work.
library;

export 'src/a11y/glass_accessibility.dart'
    show GlassAccessibility, GlassAccessibilityHost, GlassAccessibilityScope;
export 'src/core/glass_style.dart' show GlassStyle;
export 'src/core/liquid_geometry.dart' show LiquidGeometry;
export 'src/core/liquid_glass_adaptive.dart' show liquidAdaptiveAlpha;
export 'src/core/liquid_glass_profile.dart' show LiquidGlassProfile;
export 'src/core/liquid_glass_support.dart' show LiquidGlassSupport;
export 'src/kit/glass_badge.dart' show GlassBadge;
export 'src/kit/glass_button.dart' show GlassButton;
export 'src/kit/glass_chip.dart' show GlassChip;
export 'src/kit/glass_dialog.dart' show GlassDialog;
export 'src/kit/glass_icon_button.dart' show GlassIconButton;
export 'src/kit/glass_modal_surface.dart'
    show GlassModalContent, glassModalSurface;
export 'src/kit/glass_popover.dart' show GlassPopoverSurface;
export 'src/kit/glass_sheet.dart' show showGlassSheet;
export 'src/kit/glass_slider.dart' show GlassSlider;
export 'src/render/dry_liquid_glass.dart' show DryLiquidGlass;
export 'src/render/glass_emergence.dart'
    show glassEmergence, glassEmergenceAlignment;
export 'src/render/glass_hit_target.dart' show GlassHitTarget;
export 'src/render/glass_interaction.dart' show GlassInteraction;
export 'src/render/glass_pointer.dart' show GlassPointer;
export 'src/render/liquid_glass_filter.dart' show LiquidGlassFilter;
export 'src/surface/glass_surface.dart' show GlassSurface, GlassTint, OsdRole;
export 'src/surface/osd_glass.dart'
    show OsdGlass, OsdGlassMode, OsdGlassScope, resolveOsdGlassMode;
export 'src/theme/glass_theme.dart'
    show
        GlassContentBuilder,
        GlassFocusBuilder,
        GlassPressBuilder,
        GlassTheme,
        GlassTintColors;
export 'src/theme/glass_tokens.dart' show GlassTokens;
